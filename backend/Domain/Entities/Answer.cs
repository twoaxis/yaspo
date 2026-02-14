using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Entities;

public class Answer
{
    public string Id { get;  set; } = null!;
    public string Text { get; set; } = null!;
    public string QuestionId { get; set; } = null!;
    public Question Question { get; set; } = null!;
    public int Order { get; set; }
   
    public Answer() { }

    public Answer(string id, string text)
    {
        Id = id;
        Text = text;
    }
}
