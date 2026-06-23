using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Infrastructure;

public class GeminiProvider(string apiKey) : IAIProvider
{
    private readonly string _apiKey = apiKey;
    private readonly HttpClient _httpClient = new HttpClient();

    public async Task<List<Question>> GenerateQuizQuestionsAsync(string prompt)
    {
        if (string.IsNullOrWhiteSpace(_apiKey))
        {
            throw new InvalidOperationException("Gemini API key is not configured.");
        }

        var url = $"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={_apiKey}";

        var payload = new
        {
            contents = new[]
            {
                new
                {
                    role = "user",
                    parts = new[]
                    {
                        new { text = prompt }
                    }
                }
            },
            systemInstruction = new
            {
                parts = new[]
                {
                    new { text = "You are an AI assistant that generates quiz questions. You must use the generate_questions tool to return the structured questions. The requested questions can be either multiple choice (type 0) or written (type 1). For multiple choice, provide plausible answers and accurately select the correct answer by providing its 0-based index in the 'correctAnswerIndex' field. For written questions, set type to 1, correctAnswerIndex to -1, provide an empty array for answers, and provide an expected 'modelAnswer' for grading. Return exactly the questions requested." }
                }
            },
            tools = new[]
            {
                new
                {
                    functionDeclarations = new[]
                    {
                        new
                        {
                            name = "generate_questions",
                            description = "Output the generated quiz questions",
                            parameters = new
                            {
                                type = "OBJECT",
                                properties = new Dictionary<string, object>
                                {
                                    {
                                        "questions", new
                                        {
                                            type = "ARRAY",
                                            items = new
                                            {
                                                type = "OBJECT",
                                                properties = new Dictionary<string, object>
                                                {
                                                    { "title", new { type = "STRING", description = "The question text" } },
                                                    { "type", new { type = "INTEGER", description = "0 for Multiple Choice, 1 for Written" } },
                                                    { "correctAnswerIndex", new { type = "INTEGER", description = "0-based index of the correct answer among the provided answers. -1 if it is a written question." } },
                                                    { "points", new { type = "INTEGER", description = "Points for this question, usually 1" } },
                                                    { "modelAnswer", new { type = "STRING", description = "The model answer for a written question. Empty string for multiple choice." } },
                                                    {
                                                        "answers", new
                                                        {
                                                            type = "ARRAY",
                                                            items = new
                                                            {
                                                                type = "OBJECT",
                                                                properties = new Dictionary<string, object>
                                                                {
                                                                    { "text", new { type = "STRING", description = "The answer text" } }
                                                                },
                                                                required = new[] { "text" }
                                                            }
                                                        }
                                                    }
                                                },
                                                required = new[] { "title", "type", "correctAnswerIndex", "points", "modelAnswer", "answers" }
                                            }
                                        }
                                    }
                                },
                                required = new[] { "questions" }
                            }
                        }
                    }
                }
            },
            toolConfig = new
            {
                functionCallingConfig = new
                {
                    mode = "ANY",
                    allowedFunctionNames = new[] { "generate_questions" }
                }
            }
        };

        var jsonOptions = new JsonSerializerOptions { PropertyNamingPolicy = JsonNamingPolicy.CamelCase, DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull };
        var json = JsonSerializer.Serialize(payload, jsonOptions);
        var content = new StringContent(json, Encoding.UTF8, "application/json");

        var response = await _httpClient.PostAsync(url, content);
        if (!response.IsSuccessStatusCode)
        {
            var errorResponse = await response.Content.ReadAsStringAsync();
            if (response.StatusCode == System.Net.HttpStatusCode.ServiceUnavailable || 
                response.StatusCode == System.Net.HttpStatusCode.TooManyRequests ||
                errorResponse.Contains("UNAVAILABLE") || 
                errorResponse.Contains("experiencing high demand"))
            {
                throw new AIServiceUnavailableException("The AI generation service is currently experiencing high demand. Please try again in a few moments.");
            }
            throw new Exception($"Gemini API error: {response.StatusCode} - {errorResponse}");
        }

        var responseJson = await response.Content.ReadAsStringAsync();
        using var doc = JsonDocument.Parse(responseJson);

        var root = doc.RootElement;
        if (root.TryGetProperty("candidates", out var candidates) && candidates.GetArrayLength() > 0)
        {
            var candidate = candidates[0];
            if (candidate.TryGetProperty("content", out var contentElement) && contentElement.TryGetProperty("parts", out var parts) && parts.GetArrayLength() > 0)
            {
                var part = parts[0];
                if (part.TryGetProperty("functionCall", out var functionCall) && functionCall.TryGetProperty("args", out var args))
                {
                    if (args.TryGetProperty("questions", out var questionsArray))
                    {
                        var result = new List<Question>();
                        foreach (var qElement in questionsArray.EnumerateArray())
                        {
                                var q = new Question
                                {
                                    Id = Guid.NewGuid().ToString(),
                                    Title = qElement.GetProperty("title").GetString() ?? "",
                                    Type = qElement.TryGetProperty("type", out var typeProp) ? (Domain.Enums.QuestionType)typeProp.GetInt32() : Domain.Enums.QuestionType.MultipleChoice,
                                    CorrectAnswerIndex = qElement.GetProperty("correctAnswerIndex").GetInt32(),
                                    Points = qElement.GetProperty("points").GetInt32(),
                                    ModelAnswer = qElement.TryGetProperty("modelAnswer", out var maProp) ? maProp.GetString() : null,
                                    Answers = new List<Answer>()
                                };

                            if (qElement.TryGetProperty("answers", out var answersArray))
                            {
                                int order = 0;
                                foreach (var aElement in answersArray.EnumerateArray())
                                {
                                    q.Answers.Add(new Answer
                                    {
                                        Id = Guid.NewGuid().ToString(),
                                        Text = aElement.GetProperty("text").GetString() ?? "",
                                        Order = order++,
                                        QuestionId = q.Id
                                    });
                                }
                            }
                            result.Add(q);
                        }
                        return result;
                    }
                }
            }
        }

        throw new Exception("Failed to parse Gemini API response. Expected tool call not found.");
    }

    public async Task<int> GradeWrittenAnswerAsync(string questionTitle, string modelAnswer, string studentAnswer, int maxPoints)
    {
        if (string.IsNullOrWhiteSpace(_apiKey))
        {
            throw new InvalidOperationException("Gemini API key is not configured.");
        }

        var url = $"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key={_apiKey}";

        var payload = new
        {
            contents = new[]
            {
                new
                {
                    role = "user",
                    parts = new[]
                    {
                        new { text = $"Question: {questionTitle}\nModel Answer: {modelAnswer}\nStudent Answer: {studentAnswer}\nMax Points: {maxPoints}\n\nPlease grade the student's answer." }
                    }
                }
            },
            systemInstruction = new
            {
                parts = new[]
                {
                    new { text = "You are an AI assistant that grades student answers against a model answer. You must use the grade_answer tool to return the integer score awarded between 0 and maxPoints based on the accuracy of the student's answer." }
                }
            },
            tools = new[]
            {
                new
                {
                    functionDeclarations = new[]
                    {
                        new
                        {
                            name = "grade_answer",
                            description = "Output the awarded score",
                            parameters = new
                            {
                                type = "OBJECT",
                                properties = new Dictionary<string, object>
                                {
                                    { "pointsAwarded", new { type = "INTEGER", description = "The number of points awarded to the student" } }
                                },
                                required = new[] { "pointsAwarded" }
                            }
                        }
                    }
                }
            },
            toolConfig = new
            {
                functionCallingConfig = new
                {
                    mode = "ANY",
                    allowedFunctionNames = new[] { "grade_answer" }
                }
            }
        };

        var jsonOptions = new JsonSerializerOptions { PropertyNamingPolicy = JsonNamingPolicy.CamelCase, DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull };
        var json = JsonSerializer.Serialize(payload, jsonOptions);
        var content = new StringContent(json, Encoding.UTF8, "application/json");

        var response = await _httpClient.PostAsync(url, content);
        if (!response.IsSuccessStatusCode)
        {
            var errorResponse = await response.Content.ReadAsStringAsync();
            throw new Exception($"Gemini API error: {response.StatusCode} - {errorResponse}");
        }

        var responseJson = await response.Content.ReadAsStringAsync();
        using var doc = JsonDocument.Parse(responseJson);

        var root = doc.RootElement;
        if (root.TryGetProperty("candidates", out var candidates) && candidates.GetArrayLength() > 0)
        {
            var candidate = candidates[0];
            if (candidate.TryGetProperty("content", out var contentElement) && contentElement.TryGetProperty("parts", out var parts) && parts.GetArrayLength() > 0)
            {
                var part = parts[0];
                if (part.TryGetProperty("functionCall", out var functionCall) && functionCall.TryGetProperty("args", out var args))
                {
                    if (args.TryGetProperty("pointsAwarded", out var pointsElement))
                    {
                        var points = pointsElement.GetInt32();
                        // Ensure points are within valid bounds
                        return Math.Max(0, Math.Min(points, maxPoints));
                    }
                }
            }
        }

        // Fallback or error if AI doesn't return a valid grading
        throw new Exception("Failed to parse Gemini API grading response.");
    }
}
