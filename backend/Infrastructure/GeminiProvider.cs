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
                    new { text = "You are an AI assistant that generates quiz questions. You must use the generate_questions tool to return the structured questions. Return exactly the questions requested. Always specify plausible answers and accurately select the correct answer by providing its 0-based index in the 'correctAnswerIndex' field." }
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
                                                    { "correctAnswerIndex", new { type = "INTEGER", description = "0-based index of the correct answer among the provided answers" } },
                                                    { "points", new { type = "INTEGER", description = "Points for this question, usually 1" } },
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
                                                required = new[] { "title", "correctAnswerIndex", "points", "answers" }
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
                                CorrectAnswerIndex = qElement.GetProperty("correctAnswerIndex").GetInt32(),
                                Points = qElement.GetProperty("points").GetInt32(),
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

    public async Task<List<AIGradingResult>> EvaluateWrittenAnswersAsync(List<AIGradingRequest> requests)
    {
        if (string.IsNullOrWhiteSpace(_apiKey))
        {
            throw new InvalidOperationException("Gemini API key is not configured.");
        }

        if (requests == null || requests.Count == 0)
        {
            return new List<AIGradingResult>();
        }

        var url = $"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={_apiKey}";

        var promptBuilder = new StringBuilder();
        promptBuilder.AppendLine("Evaluate the following student answers against the model answer.");
        promptBuilder.AppendLine("Return the evaluation as a JSON array using the 'grade_answers' tool. For each answer, provide the suggested score based on how well it matches the model answer (partial points allowed up to MaxPoints).");

        for (int i = 0; i < requests.Count; i++)
        {
            var req = requests[i];
            promptBuilder.AppendLine($"--- Request {i} ---");
            promptBuilder.AppendLine($"AnswerId: {req.AnswerId}");
            promptBuilder.AppendLine($"Question: {req.QuestionTitle}");
            promptBuilder.AppendLine($"Model Answer: {req.ModelAnswer}");
            promptBuilder.AppendLine($"Max Points: {req.MaxPoints}");
            promptBuilder.AppendLine($"Student Answer: {req.StudentAnswer}");
            promptBuilder.AppendLine();
        }

        var payload = new
        {
            contents = new[]
            {
                new
                {
                    role = "user",
                    parts = new[]
                    {
                        new { text = promptBuilder.ToString() }
                    }
                }
            },
            systemInstruction = new
            {
                parts = new[]
                {
                    new { text = "You are an AI assistant that grades student written answers based on a model answer. Grade accurately, giving partial credit where appropriate. Ensure your scores are between 0 and MaxPoints for each question. You must output the result using the 'grade_answers' tool." }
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
                            name = "grade_answers",
                            description = "Output the graded answers",
                            parameters = new
                            {
                                type = "OBJECT",
                                properties = new Dictionary<string, object>
                                {
                                    {
                                        "evaluations", new
                                        {
                                            type = "ARRAY",
                                            items = new
                                            {
                                                type = "OBJECT",
                                                properties = new Dictionary<string, object>
                                                {
                                                    { "answerId", new { type = "STRING", description = "The AnswerId provided in the request" } },
                                                    { "suggestedScore", new { type = "INTEGER", description = "The calculated score for the student answer" } }
                                                },
                                                required = new[] { "answerId", "suggestedScore" }
                                            }
                                        }
                                    }
                                },
                                required = new[] { "evaluations" }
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
                    allowedFunctionNames = new[] { "grade_answers" }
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
                    if (args.TryGetProperty("evaluations", out var evalsArray))
                    {
                        var result = new List<AIGradingResult>();
                        foreach (var evalElement in evalsArray.EnumerateArray())
                        {
                            result.Add(new AIGradingResult
                            {
                                AnswerId = evalElement.GetProperty("answerId").GetString() ?? "",
                                SuggestedScore = evalElement.GetProperty("suggestedScore").GetInt32()
                            });
                        }
                        return result;
                    }
                }
            }
        }

        throw new Exception("Failed to parse Gemini API response. Expected tool call not found.");
    }
}
