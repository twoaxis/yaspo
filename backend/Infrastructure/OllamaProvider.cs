using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Infrastructure;

public class OllamaProvider(string apiUrl, string apiKey, string modelName) : IAIProvider
{
    private readonly string _apiUrl = apiUrl;
    private readonly string _apiKey = apiKey;
    private readonly string _modelName = modelName;
    private readonly HttpClient _httpClient = new HttpClient();

    public async Task<List<Question>> GenerateQuizQuestionsAsync(string prompt)
    {
        if (string.IsNullOrWhiteSpace(_apiUrl))
        {
            throw new InvalidOperationException("Ollama API URL is not configured.");
        }

        var payload = new
        {
            model = _modelName,
            messages = new[]
            {
                new
                {
                    role = "system",
                    content = "You are an AI assistant that generates quiz questions. You must use the generate_questions tool to return the structured questions. The requested questions can be either multiple choice (type 0) or written (type 1). For multiple choice, provide plausible answers and accurately select the correct answer by providing its 0-based index in the 'correctAnswerIndex' field. For written questions, set type to 1, correctAnswerIndex to -1, provide an empty array for answers, and provide an expected 'modelAnswer' for grading. Also, suggest an appropriate point value for each question based on its difficulty and complexity. Return exactly the questions requested."
                },
                new
                {
                    role = "user",
                    content = prompt
                }
            },
            tools = new[]
            {
                new
                {
                    type = "function",
                    function = new
                    {
                        name = "generate_questions",
                        description = "Output the generated quiz questions",
                        parameters = new
                        {
                            type = "object",
                            properties = new Dictionary<string, object>
                            {
                                {
                                    "questions", new
                                    {
                                        type = "array",
                                        items = new
                                        {
                                            type = "object",
                                            properties = new Dictionary<string, object>
                                            {
                                                { "title", new { type = "string", description = "The question text" } },
                                                { "type", new { type = "integer", description = "0 for Multiple Choice, 1 for Written" } },
                                                { "correctAnswerIndex", new { type = "integer", description = "0-based index of the correct answer among the provided answers. -1 if it is a written question." } },
                                                { "points", new { type = "integer", description = "Suggested points for this question based on its difficulty and type (e.g., 1-5)" } },
                                                { "modelAnswer", new { type = "string", description = "The model answer for a written question. Empty string for multiple choice." } },
                                                {
                                                    "answers", new
                                                    {
                                                        type = "array",
                                                        items = new
                                                        {
                                                            type = "object",
                                                            properties = new Dictionary<string, object>
                                                            {
                                                                { "text", new { type = "string", description = "The answer text" } }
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
            },
            tool_choice = new
            {
                type = "function",
                function = new { name = "generate_questions" }
            },
            stream = false
        };

        var request = new HttpRequestMessage(HttpMethod.Post, _apiUrl);
        if (!string.IsNullOrWhiteSpace(_apiKey))
        {
            request.Headers.Add("Authorization", $"Bearer {_apiKey}");
        }

        var jsonOptions = new JsonSerializerOptions { PropertyNamingPolicy = JsonNamingPolicy.CamelCase, DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull };
        var json = JsonSerializer.Serialize(payload, jsonOptions);
        request.Content = new StringContent(json, Encoding.UTF8, "application/json");

        var response = await _httpClient.SendAsync(request);
        if (!response.IsSuccessStatusCode)
        {
            var errorResponse = await response.Content.ReadAsStringAsync();
            if (response.StatusCode == System.Net.HttpStatusCode.ServiceUnavailable || 
                response.StatusCode == System.Net.HttpStatusCode.TooManyRequests)
            {
                throw new AIServiceUnavailableException("The AI generation service is currently experiencing high demand. Please try again in a few moments.");
            }
            throw new Exception($"Ollama API error: {response.StatusCode} - {errorResponse}");
        }

        var responseJson = await response.Content.ReadAsStringAsync();
        using var doc = JsonDocument.Parse(responseJson);

        var root = doc.RootElement;
        if (root.TryGetProperty("message", out var message) && message.TryGetProperty("tool_calls", out var toolCalls) && toolCalls.GetArrayLength() > 0)
        {
            var toolCall = toolCalls[0];
            if (toolCall.TryGetProperty("function", out var function) && function.TryGetProperty("arguments", out var arguments))
            {
                if (arguments.TryGetProperty("questions", out var questionsArray))
                {
                    var result = new List<Question>();
                    foreach (var qElement in questionsArray.EnumerateArray())
                    {
                        var q = new Question
                        {
                            Id = Guid.NewGuid().ToString(),
                            Title = qElement.TryGetProperty("title", out var titleProp) ? titleProp.GetString() ?? "" : "",
                            Type = qElement.TryGetProperty("type", out var typeProp) ? (Domain.Enums.QuestionType)typeProp.GetInt32() : Domain.Enums.QuestionType.MultipleChoice,
                            CorrectAnswerIndex = qElement.TryGetProperty("correctAnswerIndex", out var correctAnswerIndexProp) ? correctAnswerIndexProp.GetInt32() : -1,
                            Points = qElement.TryGetProperty("points", out var pointsProp) ? pointsProp.GetInt32() : 1,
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
                                    Text = aElement.TryGetProperty("text", out var textProp) ? textProp.GetString() ?? "" : "",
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

        throw new Exception("Failed to parse Ollama API response. Expected tool call not found.");
    }

    public async Task<int> GradeWrittenAnswerAsync(string questionTitle, string modelAnswer, string studentAnswer, int maxPoints)
    {
        if (string.IsNullOrWhiteSpace(_apiUrl))
        {
            throw new InvalidOperationException("Ollama API URL is not configured.");
        }

        var payload = new
        {
            model = _modelName,
            messages = new[]
            {
                new
                {
                    role = "system",
                    content = "You are an AI assistant that grades student answers against a model answer. You must use the grade_answer tool to return the integer score awarded between 0 and maxPoints based on the accuracy of the student's answer."
                },
                new
                {
                    role = "user",
                    content = $"Question: {questionTitle}\nModel Answer: {modelAnswer}\nStudent Answer: {studentAnswer}\nMax Points: {maxPoints}\n\nPlease grade the student's answer."
                }
            },
            tools = new[]
            {
                new
                {
                    type = "function",
                    function = new
                    {
                        name = "grade_answer",
                        description = "Output the awarded score",
                        parameters = new
                        {
                            type = "object",
                            properties = new Dictionary<string, object>
                            {
                                { "pointsAwarded", new { type = "integer", description = "The number of points awarded to the student" } }
                            },
                            required = new[] { "pointsAwarded" }
                        }
                    }
                }
            },
            tool_choice = new
            {
                type = "function",
                function = new { name = "grade_answer" }
            },
            stream = false
        };

        var request = new HttpRequestMessage(HttpMethod.Post, _apiUrl);
        if (!string.IsNullOrWhiteSpace(_apiKey))
        {
            request.Headers.Add("Authorization", $"Bearer {_apiKey}");
        }

        var jsonOptions = new JsonSerializerOptions { PropertyNamingPolicy = JsonNamingPolicy.CamelCase, DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull };
        var json = JsonSerializer.Serialize(payload, jsonOptions);
        request.Content = new StringContent(json, Encoding.UTF8, "application/json");

        var response = await _httpClient.SendAsync(request);
        if (!response.IsSuccessStatusCode)
        {
            var errorResponse = await response.Content.ReadAsStringAsync();
            throw new Exception($"Ollama API error: {response.StatusCode} - {errorResponse}");
        }

        var responseJson = await response.Content.ReadAsStringAsync();
        using var doc = JsonDocument.Parse(responseJson);

        var root = doc.RootElement;
        if (root.TryGetProperty("message", out var message) && message.TryGetProperty("tool_calls", out var toolCalls) && toolCalls.GetArrayLength() > 0)
        {
            var toolCall = toolCalls[0];
            if (toolCall.TryGetProperty("function", out var function) && function.TryGetProperty("arguments", out var arguments))
            {
                if (arguments.TryGetProperty("pointsAwarded", out var pointsElement))
                {
                    var points = pointsElement.GetInt32();
                    return Math.Max(0, Math.Min(points, maxPoints));
                }
            }
        }

        throw new Exception("Failed to parse Ollama API grading response.");
    }
}
