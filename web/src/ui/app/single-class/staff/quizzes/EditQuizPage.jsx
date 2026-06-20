import React, { useState, useEffect, useContext } from "react";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faPlus, faTrash } from "@fortawesome/free-solid-svg-icons";
import QuizzesService from "../../../../../services/quizzes.service";
import { trackEvent } from "../../../../../lib/analytics";
import { useParams, useNavigate } from "react-router-dom";
import { SkeletonCard, SkeletonTable, SkeletonPage, SkeletonOverlay } from "../../../../common/skeleton/Skeleton.jsx";
import UserContext from "../../../../../context/UserContext";
import { isAIQuizAllowed } from "../../../../../util/plan.util";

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

const LoadingOverlay = styled.div`
	width: 100%;
	height: 100%;
	display: flex;
	justify-content: center;
	align-items: center;
`;

export default function EditQuizPage() {
	const { id } = useParams();
	const navigate = useNavigate();
	const { user } = useContext(UserContext);
	const quizService = new QuizzesService();

	const [loading, setLoading] = useState(true);
	const [quizName, setQuizName] = useState("");
	const [startsAt, setStartsAt] = useState("");
	const [endsAt, setEndsAt] = useState("");
	const [Duration, setDuration] = useState("");
	const [publish, setpublish] = useState(false);
	const [aiGradingMode, setAiGradingMode] = useState("None");
	const [questions, setQuestions] = useState([]);
	const [originalData, setOriginalData] = useState(null);
	const [showAIPrompt, setShowAIPrompt] = useState(false);
	const [aiPrompt, setAiPrompt] = useState("");
	const [isGenerating, setIsGenerating] = useState(false);

	const isDirty =
		originalData &&
		(quizName !== originalData.quizName ||
			startsAt !== originalData.startsAt ||
			endsAt !== originalData.endsAt ||
			Duration !== originalData.Duration ||
			publish !== originalData.publish ||
			JSON.stringify(questions) !== originalData.questions);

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

	useEffect(() => {
		(async () => {
			try {
				const data = await quizService.getQuiz(id);

				if (data.is_published) {
					navigate(`/staff/quizzes/${id}/questions`, {
						replace: true });
					return;
				}

				setQuizName(data.title);
				setpublish(data.is_published);
				setDuration(data.time_limit_in_minutes?.toString() || "");

				const formatDate = (dateStr) => {
					if (!dateStr) return "";
					const date = new Date(dateStr);
					// Format to YYYY-MM-DDThh:mm
					const tzoffset = new Date().getTimezoneOffset() * 60000;
					const localISOTime = new Date(date - tzoffset)
						.toISOString()
						.slice(0, 16);
					return localISOTime;
				};

				const formattedStartsAt = formatDate(data.starts_at);
				const formattedEndsAt = formatDate(data.ends_at);
				const formattedQuestions = data.questions.map((q) => ({
					id: q.id,
					text: q.title,
					type: q.type === 1 ? "Written" : "MultipleChoice", // Assuming 0 is MultipleChoice, 1 is Written based on enum
					modelAnswer: q.model_answer || "",
					options: q.answers.map((ans, idx) => ({
						id: ans.id,
						value: ans.text,
						index: idx })),
					correctOptionId:
						q.answers[q.correct_answer_index]?.id || null,
					points: q.points }));

				setStartsAt(formattedStartsAt);
				setEndsAt(formattedEndsAt);
				setAiGradingMode(data.ai_grading_mode === 1 ? "Auto" : data.ai_grading_mode === 2 ? "ReviewFirst" : "None");
				setQuestions(formattedQuestions);

				setOriginalData({
					quizName: data.title,
					startsAt: formattedStartsAt,
					endsAt: formattedEndsAt,
					Duration: data.time_limit_in_minutes?.toString() || "",
					publish: data.is_published,
					questions: JSON.stringify(formattedQuestions) });

				setLoading(false);
			} catch (error) {
				console.error("Failed to fetch quiz:", error);
				setLoading(false);
			}
		})();
	}, [id]);

	const handleAddQuestion = () => {
		const newQuestion = {
			id: Date.now(),
			text: "",
			type: "MultipleChoice",
			modelAnswer: "",
			options: [],
			correctOptionId: null,
			points: 1 };
		setQuestions((prev) => [...prev, newQuestion]);
	};

	const handleQuestionTypeChange = (id, type) => {
		setQuestions((prev) =>
			prev.map((q) => (q.id === id ? { ...q, type, options: [], correctOptionId: null } : q)),
		);
	};

	const handleModelAnswerChange = (id, value) => {
		setQuestions((prev) =>
			prev.map((q) => (q.id === id ? { ...q, modelAnswer: value } : q)),
		);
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
					type: q.type === 1 ? "Written" : "MultipleChoice",
					modelAnswer: q.model_answer || "",
					options: mappedOptions,
					correctOptionId: mappedOptions[q.correct_answer_index]?.id || null,
					points: q.points || 1
				};
			});

			setQuestions(prev => [...prev, ...formattedQuestions]);
			setAiPrompt("");
			setShowAIPrompt(false);
		} catch (error) {
			console.error(error);
			const errorMsg = error.response?.data?.error || "Failed to generate questions. Please make sure the Gemini API key is configured.";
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
							) }
					: q,
			),
		);
	};
	const handleAddOption = (questionId) => {
		const newOption = {
			id: Date.now(),
			value: "" };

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
									: question.correctOptionId }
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

	const validateForm = () => {
		if (!quizName.trim()) return "Quiz Name is required";
		if (!startsAt) return "Start date is required";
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
			if (q.type === "MultipleChoice" || !q.type) {
				if (q.options.length < 2)
					return `Question ${qNum} must have at least 2 options`;
				if (q.correctOptionId === null)
					return `Question ${qNum} must have a correct answer selected`;

				for (let j = 0; j < q.options.length; j++) {
					if (!q.options[j].value.trim())
						return `Option ${j + 1} in Question ${qNum} is missing text`;
				}
			}
		}
		return null;
	};

	const handleUpdateQuiz = async (e) => {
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
				ai_grading_mode: aiGradingMode === "None" ? 0 : aiGradingMode === "Auto" ? 1 : 2,
				questions: questions.map((q) => ({
					title: q.text,
					type: q.type === "MultipleChoice" ? 0 : 1,
					model_answer: q.modelAnswer,
					correct_answer: q.type === "MultipleChoice" && q.correctOptionId
						? q.options.findIndex(
								(opt) => opt.id === q.correctOptionId,
							)
						: 0,
					points: q.points || 1,
					answers: q.type === "MultipleChoice" ? q.options.map((opt) => opt.value) : ["placeholder", "placeholder"] })) };
			await quizService.updateQuiz(id, payload);
			trackEvent("update_quiz", { quiz_id: id, title: quizName });
			navigate(`/staff/quizzes/${id}`);
		} catch (error) {
			console.error(error.response?.data);
		}
	};

	if (loading) {
		return (
			<SkeletonOverlay>
				<SkeletonCard width="120px" height="120px" />
			</SkeletonOverlay>
		);
	}

	return (
		<>
			<Form onSubmit={handleUpdateQuiz}>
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
							<InputField
								type="text"
								placeholder="Enter your question"
								value={q.text}
								onChange={(e) =>
									handleQuestionChange(q.id, e.target.value)
								}
							/>

							<div style={{ marginTop: '10px', marginBottom: '10px' }}>
								<label style={{ marginRight: '10px' }}>
									<input
										type="radio"
										name={`type-${q.id}`}
										checked={q.type === "MultipleChoice" || !q.type}
										onChange={() => handleQuestionTypeChange(q.id, "MultipleChoice")}
									/> Multiple Choice
								</label>
								<label>
									<input
										type="radio"
										name={`type-${q.id}`}
										checked={q.type === "Written"}
										onChange={() => handleQuestionTypeChange(q.id, "Written")}
									/> Written
								</label>
							</div>

							{q.type === "Written" && (
								<InputField
									type="text"
									placeholder="Model Answer (Optional)"
									value={q.modelAnswer || ""}
									onChange={(e) => handleModelAnswerChange(q.id, e.target.value)}
									style={{ marginTop: '10px' }}
								/>
							)}

							{(q.type === "MultipleChoice" || !q.type) && (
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
					<NewQuiz>Edit Quiz</NewQuiz>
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
					{isAIQuizAllowed(user?.tenant?.plan) && (
						<div style={{ marginTop: '10px' }}>
							<Label htmlFor="aiGradingMode">AI Grading Mode (Written Questions):</Label>
							<select
								id="aiGradingMode"
								value={aiGradingMode}
								onChange={(e) => setAiGradingMode(e.target.value)}
								style={{ width: '100%', padding: '10px', borderRadius: '5px', border: '1px solid #ccc', marginTop: '5px' }}
							>
								<option value="None">None</option>
								<option value="Auto">Auto-grade</option>
								<option value="ReviewFirst">Review First</option>
							</select>
						</div>
					)}
					<CheckDiv>
						<Checkbox
							checked={publish}
							type="checkbox"
							id="publish"
							onChange={(e) => setpublish(e.target.checked)}
						/>
						<label htmlFor="publish">Publish Now</label>
					</CheckDiv>

					<CreationDiv>
						<Button type="submit" style={{ width: "100%" }}>
							Update Quiz
						</Button>
					</CreationDiv>
				</Dates>
			</Form>
		</>
	);
}
