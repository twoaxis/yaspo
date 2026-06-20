import { useEffect, useState, useRef } from "react";
import styled from "styled-components";
import { useNavigate, useParams } from "react-router-dom";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faClock, faArrowLeft, faArrowRight, faThLarge } from "@fortawesome/free-solid-svg-icons";
import QuizzesService from "../../../../../../services/quizzes.service";
import { trackEvent } from "../../../../../../lib/analytics";
import { SkeletonQuizSession } from "../../../../../common/skeleton/Skeleton";
import Button from "../../../../../common/input/Button";

const Page = styled("div")`
	width: 100vw;
	height: 100vh;
	background: #f5f5f5;
	display: flex;
	flex-direction: column;
	overflow: hidden;
`;

const Header = styled("div")`
	height: 60px;
	background: white;
	display: flex;
	align-items: center;
	justify-content: space-between;
	padding: 0 40px;
	box-shadow: 0 2px 4px rgba(0,0,0,0.05);
	z-index: 10;
`;

const HeaderTitle = styled("h2")`
	font-size: 20px;
	color: #333;
	margin: 0;
	span {
		font-weight: normal;
		color: #666;
		font-size: 16px;
		margin-left: 10px;
	}
`;

const TimerContainer = styled("div")`
	background: #f0f0f0;
	padding: 8px 16px;
	border-radius: 20px;
	display: flex;
	align-items: center;
	gap: 8px;
	font-weight: bold;
	color: #333;

	&.warning {
		background: #ffebee;
		color: #d32f2f;
	}
`;

const MainContent = styled("div")`
	flex: 1;
	display: flex;
	padding: 20px;
	gap: 20px;
	overflow: hidden;
`;

const QuestionArea = styled("div")`
	flex: 1;
	background: white;
	border-radius: 8px;
	padding: 40px;
	display: flex;
	flex-direction: column;
	overflow-y: auto;
	box-shadow: 0 2px 8px rgba(0,0,0,0.05);
`;

const QuestionMeta = styled("p")`
	color: #888;
	font-size: 14px;
	margin-bottom: 20px;
	font-weight: 500;
	background: #f0f0f0;
	display: inline-block;
	padding: 6px 12px;
	border-radius: 16px;
	align-self: flex-start;
`;

const QuestionText = styled("h3")`
	font-size: 24px;
	margin-bottom: 30px;
	color: #222;
	line-height: 1.4;
`;

const OptionsContainer = styled("div")`
	display: flex;
	flex-direction: column;
	gap: 15px;
	margin-bottom: 40px;
`;

const OptionButton = styled("button")`
	padding: 18px 25px;
	text-align: left;
	border: 2px solid ${props => props.selected ? 'var(--color-primary)' : '#e0e0e0'};
	background: ${props => props.selected ? 'var(--color-primary)' : '#f9f9f9'};
	color: ${props => props.selected ? 'white' : '#333'};
	border-radius: 8px;
	font-size: 16px;
	cursor: pointer;
	transition: all 0.2s;
	font-weight: 500;

	&:hover {
		background: ${props => props.selected ? 'var(--color-primary)' : '#eee'};
		border-color: ${props => props.selected ? 'var(--color-primary)' : '#ccc'};
	}
`;

const NavigationBar = styled("div")`
	display: flex;
	justify-content: space-between;
	margin-top: auto;
	border-top: 1px solid #eee;
	padding-top: 20px;
`;

const Sidebar = styled("div")`
	width: 300px;
	background: white;
	border-radius: 8px;
	padding: 20px;
	display: flex;
	flex-direction: column;
	box-shadow: 0 2px 8px rgba(0,0,0,0.05);
`;

const SidebarTitle = styled("h4")`
	margin-bottom: 20px;
	display: flex;
	align-items: center;
	gap: 10px;
	color: #444;
	font-size: 18px;
`;

const QuestionGrid = styled("div")`
	display: grid;
	grid-template-columns: repeat(4, 1fr);
	gap: 10px;
`;

const QuestionNumber = styled("button")`
	aspect-ratio: 1;
	border: none;
	background: ${props => props.active ? 'var(--color-primary)' : (props.answered ? '#e0e0e0' : '#f5f5f5')};
	color: ${props => props.active ? 'white' : (props.answered ? '#333' : '#888')};
	border-radius: 8px;
	font-weight: bold;
	cursor: pointer;
	transition: all 0.2s;

	&:hover {
		background: ${props => props.active ? 'var(--color-primary)' : '#ddd'};
	}
`;

const LoadingOverlay = styled("div")`
	position: fixed;
	top: 0;
	left: 0;
	width: 100vw;
	height: 100vh;
	background: rgba(255,255,255,0.9);
	display: flex;
	justify-content: center;
	align-items: center;
	z-index: 1000;
	font-size: 40px;
	color: var(--color-primary);
`;

export default function QuizSessionPage() {
	const { id: quizId } = useParams();
	const navigate = useNavigate();
	const quizService = new QuizzesService();

	const [session, setSession] = useState(null);
	const [currentQuestionIndex, setCurrentQuestionIndex] = useState(0);
	const [answers, setAnswers] = useState({});
	const [timeLeft, setTimeLeft] = useState(null);
	const [loading, setLoading] = useState(true);
	const [submitting, setSubmitting] = useState(false);

	const timerRef = useRef(null);

	useEffect(() => {
		const loadSession = async () => {
			try {
				const storedSession = localStorage.getItem(`quiz_session_${quizId}`);
				let sessionData;

				if (storedSession) {
					sessionData = JSON.parse(storedSession);
					if (new Date(sessionData.endTime) < new Date()) {
						alert("Time is up! Submitting quiz.");
					}

					const storedAnswers = localStorage.getItem(`quiz_answers_${quizId}`);
					if (storedAnswers) {
						setAnswers(JSON.parse(storedAnswers));
					}
				} else {
					sessionData = await quizService.startQuiz(quizId);
					if (sessionData.start_time) sessionData.startTime = new Date(sessionData.start_time).toISOString();
					if (sessionData.end_time) sessionData.endTime = new Date(sessionData.end_time).toISOString();
					// Ensure type property defaults to MultipleChoice if missing
					if (sessionData.questions) {
						sessionData.questions = sessionData.questions.map(q => ({
							...q,
							type: q.type !== undefined ? (q.type === 1 ? "Written" : "MultipleChoice") : (q.answers && q.answers.length > 0 ? "MultipleChoice" : "Written")
						}));
					}

					localStorage.setItem(`quiz_session_${quizId}`, JSON.stringify(sessionData));
				}

				setSession(sessionData);
			} catch (err) {
				console.error("Failed to start quiz", err);
				alert("Failed to start quiz. You may have already taken it or it is unavailable.");
				navigate("/student/quizzes");
			} finally {
				setLoading(false);
			}
		};

		loadSession();

		return () => clearInterval(timerRef.current);
	}, [quizId, navigate]);

	useEffect(() => {
		if (!session) return;

        const endTimeStr = session.endTime || session.end_time;

		if (!endTimeStr) {
            console.warn("No end time found in session data", session);
            setTimeLeft(0);
            return;
        }

		const endTime = new Date(endTimeStr).getTime();

		const updateTimer = () => {
			const now = new Date().getTime();
			const distance = endTime - now;

			if (distance < 0) {
				clearInterval(timerRef.current);
				setTimeLeft(0);
				handleSubmit();
			} else {
				setTimeLeft(distance);
			}
		};

		updateTimer();
		timerRef.current = setInterval(updateTimer, 1000);

		return () => clearInterval(timerRef.current);
	}, [session]);

	useEffect(() => {
		if (Object.keys(answers).length > 0) {
			localStorage.setItem(`quiz_answers_${quizId}`, JSON.stringify(answers));
		}
	}, [answers, quizId]);

	useEffect(() => {
		const handleBeforeUnload = (e) => {
			e.preventDefault();
			e.returnValue = '';
		};
		window.addEventListener('beforeunload', handleBeforeUnload);
		return () => window.removeEventListener('beforeunload', handleBeforeUnload);
	}, []);

	const handleAnswerSelect = (questionId, answerIndex) => {
		setAnswers(prev => ({
			...prev,
			[questionId]: { ...prev[questionId], selectedAnswerIndex: answerIndex }
		}));
	};

	const handleWrittenAnswerChange = (questionId, text) => {
		setAnswers(prev => ({
			...prev,
			[questionId]: { ...prev[questionId], writtenAnswer: text }
		}));
	};

	const handleSubmit = async () => {
		if (submitting) return;
		setSubmitting(true);

		try {
			const formattedAnswers = Object.entries(answers).map(([qId, ans]) => ({
				questionId: qId,
				selectedAnswerIndex: ans?.selectedAnswerIndex !== undefined ? ans.selectedAnswerIndex : null,
				writtenAnswer: ans?.writtenAnswer || null
			}));

			const result = await quizService.submitQuiz(quizId, formattedAnswers);

			localStorage.removeItem(`quiz_session_${quizId}`);
			localStorage.removeItem(`quiz_answers_${quizId}`);

			trackEvent("submit_quiz", { quiz_id: quizId, answers_count: formattedAnswers.length });

			navigate(`/student/quizzes/${quizId}/result`, { state: { result } });
		} catch (err) {
			console.error("Submission failed", err);
			alert("Failed to submit quiz. Please try again.");
			setSubmitting(false);
		}
	};

	const formatTime = (ms) => {
		if (ms === null || isNaN(ms)) return "--:--";
		const totalSeconds = Math.max(0, Math.floor(ms / 1000));
		const hours = Math.floor(totalSeconds / 3600);
		const minutes = Math.floor((totalSeconds % 3600) / 60);
		const seconds = totalSeconds % 60;

		const mmss = `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
		return hours > 0 ? `${hours.toString().padStart(2, '0')}:${mmss}` : mmss;
	};

	if (loading) return <SkeletonQuizSession />;
	if (!session) return null;

	const currentQuestion = session.questions[currentQuestionIndex];
	const isLastQuestion = currentQuestionIndex === session.questions.length - 1;

	return (
		<Page>
			<Header>
				<HeaderTitle>{session.title}</HeaderTitle>
				<TimerContainer className={timeLeft < 60000 ? "warning" : ""}>
					<FontAwesomeIcon icon={faClock} />
					{formatTime(timeLeft)}
				</TimerContainer>
			</Header>

			<MainContent>
				<QuestionArea>
					<QuestionMeta>Question {currentQuestionIndex + 1} out of {session.questions.length}</QuestionMeta>
					<QuestionText>{currentQuestion.title}</QuestionText>

					{currentQuestion.type === "Written" ? (
						<textarea
							style={{ width: '100%', height: '200px', padding: '15px', borderRadius: '8px', border: '1px solid #ccc', fontSize: '16px', fontFamily: 'inherit', resize: 'vertical', marginBottom: '40px' }}
							placeholder="Type your answer here..."
							value={answers[currentQuestion.id]?.writtenAnswer || ""}
							onChange={(e) => handleWrittenAnswerChange(currentQuestion.id, e.target.value)}
						/>
					) : (
						<OptionsContainer>
							{currentQuestion.answers.map((answer, idx) => (
								<OptionButton
									key={answer.id}
									selected={answers[currentQuestion.id]?.selectedAnswerIndex === idx}
									onClick={() => handleAnswerSelect(currentQuestion.id, idx)}
								>
									{String.fromCharCode(65 + idx)}. {answer.text}
								</OptionButton>
							))}
						</OptionsContainer>
					)}

					<NavigationBar>
						<Button
							disabled={currentQuestionIndex === 0}
							onClick={() => setCurrentQuestionIndex(prev => prev - 1)}
							style={{ background: 'transparent', color: '#666', border: '1px solid #ccc' }}
						>
							<FontAwesomeIcon icon={faArrowLeft} style={{ marginRight: '8px' }} /> Previous
						</Button>

						{isLastQuestion ? (
							<Button onClick={handleSubmit} disabled={submitting}>
								{submitting ? 'Submitting...' : 'Submit Quiz'}
							</Button>
						) : (
							<Button onClick={() => setCurrentQuestionIndex(prev => prev + 1)}>
								Next <FontAwesomeIcon icon={faArrowRight} style={{ marginLeft: '8px' }} />
							</Button>
						)}
					</NavigationBar>
				</QuestionArea>

				<Sidebar>
					<SidebarTitle><FontAwesomeIcon icon={faThLarge} /> Questions</SidebarTitle>
					<QuestionGrid>
						{session.questions.map((q, idx) => (
							<QuestionNumber
								key={q.id}
								active={currentQuestionIndex === idx}
								answered={answers[q.id] !== undefined}
								onClick={() => setCurrentQuestionIndex(idx)}
							>
								{idx + 1}
							</QuestionNumber>
						))}
					</QuestionGrid>
				</Sidebar>
			</MainContent>
		</Page>
	);
}
