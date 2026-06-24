import React, { useState, useEffect, useContext } from "react";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faPlus, faTrash } from "@fortawesome/free-solid-svg-icons";
import { useNavigate } from "react-router-dom";
import QuizzesService from "../../../../../../services/quizzes.service";
import { trackEvent } from "../../../../../../lib/analytics";
import UserContext from "../../../../../../context/UserContext";
import { isAIQuizAllowed } from "../../../../../../util/plan.util";

const Form = styled.form`
	width: 100%;
	height: 100%;
	display: flex;
`;
const QuestionContent = styled.div`
	flex: 3;
	display: flex;
	align-items: center;
	padding: 20px 0 20px 0;
	flex-direction: column;
	overflow-y: auto;
`;
const QuestionDiv = styled.div`
	width: 90%;
	background-color: #e3e3e3;
	margin: 10px;
	padding: 20px;
	border-radius: 5px;
`;
const InputField = styled.input`
	width: 100%;
	padding: 10px;
	border: 1px solid #838383;
	border-radius: 8px;
	outline: none;
	margin-bottom: 10px;
`;
const InputOption = styled.input`
	width: 100%;
	padding: 10px;
	border: none;
	outline: none;
	background: none;
`;
const Dates = styled.div`
	flex: 2;
	background-color: var(--color-background-secondary);
	padding: 20px;
	height: 100%;
	display: flex;
	flex-direction: column;
	overflow-y: auto;
`;
const Title = styled.p`
	margin-bottom: 10px;
`;
const NewQuiz = styled.h1`
	font-weight: 300;
	font-size: 40px;
	margin-bottom: 10px;
`;
const Label = styled.label`
	font-size: 15px;
	display: block;
	width: 100%;
	color: #888;
`;
const DateDiv = styled.div`
	width: 45%;
	display: inline-block;
	margin-block: 10px;
`;
const Div = styled.div`
	display: flex;
	justify-content: space-between;
`;
const OptionDiv = styled.div`
	display: flex;
	gap: 10px;
`;
const CreationDiv = styled.div`
	display: flex;
	align-items: flex-end;
	justify-content: center;
	width: 100%;
	margin-top: auto;
	padding-top: 20px;
`;
const QuestionButton = styled(Button)`
	background-color: white;
	border: 2px solid black;
	height: 150px;
	padding: 50px;
	width: 90%;
	color: black;
	margin-top: 20px;
`;
const OptionButton = styled(Button)`
	padding: 10px;
	height: 25px;
	width: 25px;
	display: flex;
	align-items: center;
	justify-content: center;
`;

const FaPlus = styled(FontAwesomeIcon)`
	font-size: 25px;
	margin-bottom: 5px;
`;
const OptionRow = styled.div`
	display: flex;
	gap: 10px;
	align-items: center;
`;
const CheckBoxInput = styled.input`
	accent-color: var(--color-primary);
	width: 20px;
	height: 20px;
`;
const CancellationButton = styled(Button)`
	background: none;
	color: black;
	font-size: 20px;
`;
const FaTrashIcon = styled(FontAwesomeIcon)`
	color: gray;
	cursor: pointer;
`;
const CheckDiv = styled.div`
	display: flex;
	align-items: center;
	margin-top: 10px;
`;
const Checkbox = styled.input`
	border: 1px solid #838383;
	border-radius: 8px;
	outline: none;
	margin-inline: 5px;
	accent-color: var(--color-primary);
`;
const AIGenerationDiv = styled.div`
	width: 90%;
	background-color: #e0f7fa;
	margin: 10px;
	padding: 20px;
	border-radius: 5px;
	display: flex;
	flex-direction: column;
	gap: 10px;
`;
export default function CreateQuizPage() {
	const navigate = useNavigate();
	const { user } = useContext(UserContext);
	const quizService = new QuizzesService();
	const [quizName, setQuizName] = useState("");
	const [startsAt, setStartsAt] = useState("");
	const [endsAt, setEndsAt] = useState("");
	const [Duration, setDuration] = useState("");
	const [publish, setpublish] = useState(false);
	const [questions, setQuestions] = useState([]);
	const [showAIPrompt, setShowAIPrompt] = useState(false);
	const [aiPrompt, setAiPrompt] = useState("");
	const [isGenerating, setIsGenerating] = useState(false);
	const [autoGrade, setAutoGrade] = useState(false);
	const [showMarksAtEnd, setShowMarksAtEnd] = useState(true);

	const canAutoGrade = isAIQuizAllowed(user?.tenant?.plan) && questions.some(q => q.type === 1);

	useEffect(() => {
		if (!canAutoGrade && autoGrade) {
			setAutoGrade(false);
		}
	}, [canAutoGrade, autoGrade]);

	const isDirty =
		quizName || startsAt || endsAt || Duration || questions.length > 0;

	useEffect(() => {
		const handleBeforeUnload = (e) => {
			if (isDirty) {
				e.preventDefault();
				e.returnValue = "";
			}
		};
		window.addEventListener("beforeunload", handleBeforeUnload);
		return () =>
			window.removeEventListener("beforeunload", handleBeforeUnload);
	}, [isDirty]);

	const handleAddQuestion = () => {
		const newQuestion = {
			id: Date.now(),
			text: "",
			options: [],
			correctOptionId: null,
			type: 0,
			modelAnswer: "",
			points: 1,
		};
		setQuestions((prev) => [...prev, newQuestion]);
	};

	const handleAIGenerate = async () => {
		if (!aiPrompt.trim()) return;
		setIsGenerating(true);
		try {
			const generatedQuestions = await quizService.generateQuestions(aiPrompt);
			const formattedQuestions = generatedQuestions.map(q => {
				const mappedOptions = q.answers.map(a => ({ id: Date.now() + Math.random(), value: a.text }));
				return {
					id: Date.now() + Math.random(),
					text: q.title,
					options: mappedOptions,
					correctOptionId: mappedOptions[q.correct_answer_index]?.id || null,
					type: q.type || 0,
					modelAnswer: q.model_answer || "",
					points: q.points || 1,
				};
			});

			setQuestions(prev => [...prev, ...formattedQuestions]);
			setAiPrompt("");
			setShowAIPrompt(false);
		} catch (error) {
			console.error(error);
			let errorMsg = error.response?.data?.error || "Failed to generate questions. Please make sure the Gemini API key is configured.";
			if (error.response?.status === 429 || error.response?.status === 503) {
				errorMsg = "The AI model is currently experiencing high traffic. Please try again later.";
			}
			alert(errorMsg);
		} finally {
			setIsGenerating(false);
		}
	};

	const handleQuestionChange = (id, value) => {
		setQuestions((prev) =>
			prev.map((q) => (q.id === id ? { ...q, text: value } : q)),
		);
	};
	const handleOptionChange = (questionId, optionId, value) => {
		setQuestions((prev) =>
			prev.map((q) =>
				q.id === questionId
					? {
							...q,
							options: q.options.map((opt) =>
								opt.id === optionId ? { ...opt, value } : opt,
							),
						}
					: q,
			),
		);
	};
	const handleAddOption = (questionId) => {
		const newOption = {
			id: Date.now(),
			value: "",
		};

		setQuestions((prev) =>
			prev.map((question) =>
				question.id === questionId
					? { ...question, options: [...question.options, newOption] }
					: question,
			),
		);
	};

	const handleDeleteOption = (questionId, optionId) => {
		setQuestions((prev) =>
			prev.map((question) =>
				question.id === questionId
					? {
							...question,
							options: question.options.filter(
								(opt) => opt.id !== optionId,
							),
							correctOptionId:
								question.correctOptionId === optionId
									? null
									: question.correctOptionId,
						}
					: question,
			),
		);
	};
	const handleDeleteQuestion = (questionId) => {
		setQuestions((prev) =>
			prev.filter((question) => question.id !== questionId),
		);
	};
	const handleCorrectAnswer = (questionId, optionId) => {
		setQuestions((prev) =>
			prev.map((q) =>
				q.id === questionId ? { ...q, correctOptionId: optionId } : q,
			),
		);
	};

	const handleTypeChange = (questionId, newType) => {
		setQuestions((prev) =>
			prev.map((q) =>
				q.id === questionId ? { ...q, type: newType } : q,
			),
		);
	};

	const handleModelAnswerChange = (questionId, newModelAnswer) => {
		setQuestions((prev) =>
			prev.map((q) =>
				q.id === questionId ? { ...q, modelAnswer: newModelAnswer } : q,
			),
		);
	};

	const handlePointsChange = (questionId, newPoints) => {
		setQuestions((prev) =>
			prev.map((q) =>
				q.id === questionId ? { ...q, points: newPoints } : q,
			),
		);
	};

	const validateForm = () => {
		if (!quizName.trim()) return "Quiz Name is required";
		if (!startsAt) return "Start date is required";
		if (new Date(startsAt) < new Date(Date.now() - 5 * 60000))
			return "Start date cannot be in the past";
		if (!endsAt) return "End date is required";
		if (new Date(endsAt) <= new Date(startsAt))
			return "End date must be after start date";
		if (!Duration || Number(Duration) <= 0)
			return "A valid Duration is required";
		if (questions.length === 0) return "At least one question is required";

		for (let i = 0; i < questions.length; i++) {
			const q = questions[i];
			const qNum = i + 1;
			if (!q.text.trim()) return `Question ${qNum} text is required`;
			
			if (q.type === 0) {
				if (q.options.length < 2)
					return `Question ${qNum} must have at least 2 options`;
				if (q.correctOptionId === null)
					return `Question ${qNum} must have a correct answer selected`;

				for (let j = 0; j < q.options.length; j++) {
					if (!q.options[j].value.trim())
						return `Option ${j + 1} in Question ${qNum} is missing text`;
				}
			} else {
				// Written type: no options required. Model answer optional, but requires AI plan to use.
			}
		}
		return null;
	};

	const handleCreateQuiz = async (e) => {
		e.preventDefault();

		const errorMsg = validateForm();
		if (errorMsg) {
			alert(errorMsg);
			return;
		}

		try {
			const toServerDate = (dateStr) => {
				if (!dateStr) return null;
				const date = new Date(dateStr);
				return date.toISOString();
			};

			const payload = {
				title: quizName,
				is_published: publish,
				starts_at: toServerDate(startsAt),
				ends_at: toServerDate(endsAt),
				time_limit_in_minutes: Number(Duration),
				questions: questions.map((q) => ({
					title: q.text,
					correct_answer: q.correctOptionId
						? q.options.findIndex(
								(opt) => opt.id === q.correctOptionId,
							)
						: 0, // 0 for written where it doesn't matter
					points: Number(q.points) || 1,
					type: q.type,
					model_answer: q.modelAnswer || null,
					answers: q.type === 0 ? q.options.map((opt) => opt.value) : [],
				})),
				auto_grade: autoGrade,
				show_marks_at_end: showMarksAtEnd,
			};
			await quizService.createQuiz(payload);
			trackEvent("create_quiz", {
				title: quizName,
				question_count: questions.length,
			});
			setQuestions([]);
			setDuration("");
			setQuizName("");
			setEndsAt("");
			setStartsAt("");
			navigate("../", { relative: "path" });
		} catch (error) {
			console.error(error.response?.data);
		}
	};

	return (
		<>
			<Form onSubmit={handleCreateQuiz}>
				<QuestionContent>
					{questions.map((q, index) => (
						<QuestionDiv key={q.id}>
							<Div>
								<Title>Question {index + 1}</Title>
								<FaTrashIcon
									icon={faTrash}
									onClick={() => handleDeleteQuestion(q.id)}
								/>
							</Div>
							<div style={{ display: 'flex', gap: '20px', alignItems: 'center' }}>
								<div style={{ flex: 1 }}>
									<InputField
										type="text"
										placeholder="Enter your question"
										value={q.text}
										onChange={(e) =>
											handleQuestionChange(q.id, e.target.value)
										}
									/>
								</div>
								<div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
									<Label style={{ margin: 0 }}>Points:</Label>
									<InputField
										type="number"
										value={q.points || 1}
										onChange={(e) => handlePointsChange(q.id, e.target.value)}
										style={{ width: '80px', padding: '10px' }}
										min="1"
									/>
								</div>
							</div>

							<div style={{ display: 'flex', gap: '20px', marginTop: '10px' }}>
								<label style={{ marginRight: "10px" }}>Question Type:</label>
								<select 
									value={q.type} 
									onChange={(e) => handleTypeChange(q.id, Number(e.target.value))}
									style={{ padding: "5px", borderRadius: "5px" }}
								>
									<option value={0}>Multiple Choice</option>
									<option value={1}>Written</option>
								</select>
							</div>

							{q.type === 0 ? (
								<>
									{q.options.length === 0 && (
										<Title>No options yet</Title>
									)}

									{q.options.map((opt, indx) => (
										<OptionRow key={opt.id}>
											<CheckBoxInput
												type="radio"
												name={`correct-${q.id}`}
												checked={q.correctOptionId === opt.id}
												onChange={() =>
													handleCorrectAnswer(q.id, opt.id)
												}
											/>

											<InputOption
												type="text"
												placeholder={`Option ${indx + 1}`}
												value={opt.value}
												onChange={(e) =>
													handleOptionChange(
														q.id,
														opt.id,
														e.target.value,
													)
												}
											/>

											<CancellationButton
												type="button"
												onClick={() =>
													handleDeleteOption(q.id, opt.id)
												}
											>
												x
											</CancellationButton>
										</OptionRow>
									))}

									<OptionDiv>
										<OptionButton
											type="button"
											onClick={() => handleAddOption(q.id)}
										>
											<FontAwesomeIcon icon={faPlus} />
										</OptionButton>
										<p>Add option</p>
									</OptionDiv>
								</>
							) : (
								<>
									<div style={{ 
										padding: "12px 16px", 
										background: isAIQuizAllowed(user?.tenant?.plan) ? "#e8f5e9" : "#fff3e0", 
										borderRadius: "8px", 
										border: `1px solid ${isAIQuizAllowed(user?.tenant?.plan) ? "#a5d6a7" : "#ffe0b2"}`,
										marginBottom: "10px" 
									}}>
										{isAIQuizAllowed(user?.tenant?.plan) ? (
											<p style={{ margin: 0, fontSize: "14px", color: "#2e7d32" }}>
												✨ <strong>AI Grading Enabled</strong> — Provide a model answer below and the AI will automatically grade student responses.
											</p>
										) : (
											<p style={{ margin: 0, fontSize: "14px", color: "#e65100" }}>
												📝 <strong>Manual Grading Required</strong> — Written answers will need to be graded manually. Upgrade your plan to enable AI auto-grading.
											</p>
										)}
									</div>
									{isAIQuizAllowed(user?.tenant?.plan) && (
										<div style={{ marginTop: "10px" }}>
											<label>Model Answer (for AI Grading):</label>
											<textarea
												style={{ width: "100%", padding: "10px", borderRadius: "5px", border: "1px solid #838383", minHeight: "80px", marginTop: "5px" }}
												placeholder="Enter an ideal answer for the AI to compare against..."
												value={q.modelAnswer}
												onChange={(e) => handleModelAnswerChange(q.id, e.target.value)}
											/>
										</div>
									)}
								</>
							)}
						</QuestionDiv>
					))}

					<QuestionButton type="button" onClick={handleAddQuestion}>
						<FaPlus icon={faPlus} />
						<p>Add Question</p>
					</QuestionButton>

					{isAIQuizAllowed(user?.tenant?.plan) && !showAIPrompt && (
						<QuestionButton type="button" onClick={() => setShowAIPrompt(true)} style={{ marginTop: '10px', height: '100px', padding: '20px', borderColor: '#00796b', color: '#00796b' }}>
							<p>✨ Auto-Generate with AI</p>
						</QuestionButton>
					)}

					{isAIQuizAllowed(user?.tenant?.plan) && showAIPrompt && (
						<AIGenerationDiv>
							<Title>Generate Questions with AI</Title>
							<InputField
								type="text"
								placeholder="E.g., Create 3 multiple choice questions about the solar system"
								value={aiPrompt}
								onChange={(e) => setAiPrompt(e.target.value)}
								disabled={isGenerating}
							/>
							<div style={{ display: 'flex', gap: '10px' }}>
								<Button type="button" onClick={handleAIGenerate} disabled={isGenerating || !aiPrompt.trim()}>
									{isGenerating ? "Generating..." : "Generate"}
								</Button>
								<Button type="button" onClick={() => setShowAIPrompt(false)} disabled={isGenerating} style={{ backgroundColor: '#ccc', color: 'black' }}>
									Cancel
								</Button>
							</div>
						</AIGenerationDiv>
					)}
				</QuestionContent>

				<Dates>
					<NewQuiz>New Quiz</NewQuiz>
					<Label htmlFor="QuizName">Quiz Name:</Label>
					<InputField
						value={quizName}
						onChange={(e) => setQuizName(e.target.value)}
						type="text"
						id="QuizName"
						placeholder="Enter Name"
					/>
					<Div>
						<DateDiv>
							<Label htmlFor="StartDate">Start date:</Label>
							<InputField
								id="StartDate"
								type="datetime-local"
								value={startsAt}
								onChange={(e) => setStartsAt(e.target.value)}
							/>
						</DateDiv>

						<DateDiv>
							<Label htmlFor="EndDate">End date:</Label>
							<InputField
								id="EndDate"
								value={endsAt}
								type="datetime-local"
								onChange={(e) => setEndsAt(e.target.value)}
							/>
						</DateDiv>
					</Div>
					<Label htmlFor="QuizDuration">Quiz Duration:</Label>
					<InputField
						value={Duration}
						type="number"
						id="QuizDuration"
						placeholder="Enter Time"
						onChange={(e) => setDuration(e.target.value)}
					/>
					<CheckDiv>
						<Checkbox
							checked={publish}
							type="checkbox"
							id="publish"
							onChange={(e) => setpublish(e.target.checked)}
						/>
						<label htmlFor="publish">Publish Now</label>
					</CheckDiv>

					<CheckDiv>
						<Checkbox
							checked={autoGrade}
							type="checkbox"
							id="autoGrade"
							onChange={(e) => setAutoGrade(e.target.checked)}
							disabled={!canAutoGrade}
						/>
						<label htmlFor="autoGrade" style={{ color: canAutoGrade ? 'inherit' : '#999' }}>Auto Grade Written Answers (Requires AI & Written Questions)</label>
					</CheckDiv>

					<CheckDiv>
						<Checkbox
							checked={showMarksAtEnd}
							type="checkbox"
							id="showMarksAtEnd"
							onChange={(e) => setShowMarksAtEnd(e.target.checked)}
						/>
						<label htmlFor="showMarksAtEnd">Show Score to Students Immediately</label>
					</CheckDiv>

					<CreationDiv>
						<Button type="submit" style={{ width: "100%" }}>
							Create Quiz
						</Button>
					</CreationDiv>
				</Dates>
			</Form>
		</>
	);
}
