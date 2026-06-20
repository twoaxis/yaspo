import React, { useState, useEffect } from "react";
import styled from "styled-components";
import { useParams } from "react-router-dom";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faSpinner,
	faCheckCircle,
	faTimesCircle,
} from "@fortawesome/free-solid-svg-icons";
import QuizzesService from "../../../../../services/quizzes.service";
import { SkeletonQuizSubmissionDetails, SkeletonQuizSubmissions } from "../../../../common/skeleton/Skeleton";

const Container = styled.div`
	display: flex;
	width: 100%;
	min-height: 100%;
`;

const Sidebar = styled.div`
	width: 350px;
	border-right: 1px solid #eee;
	padding: 30px;
	background-color: #fafafa;
	position: sticky;
	top: 0;
	height: 100vh;
	overflow-y: auto;
`;
const Title = styled.h3`
	margin-bottom: 20px;
	font-weight: 300;
	font-size: 28px;
`;

const Content = styled.div`
	flex: 1;
	padding: 40px;
`;

const SubmissionItem = styled.div`
	padding: 15px;
	margin-bottom: 10px;
	border-radius: 8px;
	cursor: pointer;
	background-color: ${(props) =>
		props.active ? "var(--color-primary)" : "white"};
	color: ${(props) => (props.active ? "white" : "black")};
	border: 1px solid
		${(props) => (props.active ? "var(--color-primary)" : "#eee")};
	transition: all 0.2s;

	&:hover {
		background-color: ${(props) =>
			props.active ? "var(--color-primary)" : "#f0f0f0"};
	}
`;

const StudentName = styled.p`
	font-weight: bold;
	margin: 0 0 5px 0;
`;

const SubmissionMeta = styled.p`
	font-size: 14px;
	margin: 0;
	opacity: 0.8;
`;

const QuestionCard = styled.div`
	background-color: white;
	padding: 20px;
	border-radius: 12px;
	margin-bottom: 20px;
	border: 1px solid #eee;
`;

const QuestionHeader = styled.div`
	display: flex;
	justify-content: space-between;
	margin-bottom: 15px;
	align-items: center;
`;

const AnswerOption = styled.div`
	display: flex;
	align-items: center;
	gap: 10px;
	padding: 10px;
	border-radius: 8px;
	margin-bottom: 5px;
	border: 1px solid ${(props) => props.statusColor || "#eee"};
	background-color: ${(props) => props.statusBg || "transparent"};
`;

const StatusIcon = styled(FontAwesomeIcon)`
	color: ${(props) => props.color};
`;

const ScoreBadge = styled.div`
	background-color: var(--color-primary);
	color: white;
	padding: 4px 12px;
	border-radius: 20px;
	font-size: 14px;
`;

const LoadingContainer = styled.div`
	display: flex;
	justify-content: center;
	align-items: center;
	height: 100%;
	width: 100%;
`;

export default function QuizSubmissionsPage() {
	const { id } = useParams();
	const quizService = new QuizzesService();

	const [submissions, setSubmissions] = useState([]);
	const [manualGrades, setManualGrades] = useState({});
	const [isSavingGrade, setIsSavingGrade] = useState({});
	const [quiz, setQuiz] = useState(null);
	const [selectedSubmission, setSelectedSubmission] = useState(null);
	const [submissionDetails, setSubmissionDetails] = useState(null);
	const [loading, setLoading] = useState(true);
	const [detailsLoading, setDetailsLoading] = useState(false);

	useEffect(() => {
		(async () => {
			try {
				const [quizData, subsData] = await Promise.all([
					quizService.getQuiz(id),
					quizService.getSubmissions(id),
				]);
				setQuiz(quizData);
				setSubmissions(subsData);
				setLoading(false);
			} catch (error) {
				console.error("Failed to fetch submissions:", error);
				setLoading(false);
			}
		})();
	}, [id]);

	const fetchSubmissionDetails = async (submissionId) => {
		setDetailsLoading(true);
		try {
			const details = await quizService.getSubmissionDetails(
				id,
				submissionId,
			);
			setSubmissionDetails(details);
			setDetailsLoading(false);
		} catch (error) {
			console.error("Failed to fetch submission details:", error);
			setDetailsLoading(false);
		}
	};

	const handleSelectSubmission = (sub) => {
		setSelectedSubmission(sub);
		fetchSubmissionDetails(sub.id);
	};

	const handleGradeChange = (answerId, value) => {
		setManualGrades(prev => ({ ...prev, [answerId]: value }));
	};

	const submitGrade = async (answerId, maxPoints) => {
		const score = parseInt(manualGrades[answerId]);
		if (isNaN(score) || score < 0 || score > maxPoints) {
			alert(`Please enter a valid score between 0 and ${maxPoints}.`);
			return;
		}

		setIsSavingGrade(prev => ({ ...prev, [answerId]: true }));
		try {
			await quizService.gradeSubmissionAnswer(id, selectedSubmission.id, answerId, score);
			alert("Grade saved successfully!");
			// Refresh details to reflect new grade
			await fetchSubmissionDetails(selectedSubmission.id);

			// Refresh the submissions list to reflect new total score
			const subsData = await quizService.getSubmissions(id);
			setSubmissions(subsData);
			setSelectedSubmission(subsData.find(s => s.id === selectedSubmission.id));

			// Clear manual grade input as it's now saved
			setManualGrades(prev => {
				const next = { ...prev };
				delete next[answerId];
				return next;
			});
		} catch (error) {
			console.error("Failed to save grade:", error);
			alert("Failed to save grade.");
		} finally {
			setIsSavingGrade(prev => ({ ...prev, [answerId]: false }));
		}
	};

	if (loading) {
		return <SkeletonQuizSubmissions />;
	}

	return (
		<Container>
			<Sidebar>
				<Title>Submissions ({submissions.length})</Title>
				{submissions.map((sub) => (
					<SubmissionItem
						key={sub.id}
						active={selectedSubmission?.id === sub.id}
						onClick={() => handleSelectSubmission(sub)}
					>
						<StudentName>{sub.studentName}</StudentName>
						<SubmissionMeta>
							Score: {sub.totalScore}/{quiz?.total_points}
						</SubmissionMeta>
						<SubmissionMeta>
							{new Date(sub.submittedAt).toLocaleDateString()}
						</SubmissionMeta>
					</SubmissionItem>
				))}
			</Sidebar>

			<Content>
				{!selectedSubmission ? (
					<div
						style={{
							textAlign: "center",
							marginTop: "100px",
							color: "#888",
						}}
					>
						Select a student to view their answers
					</div>
				) : detailsLoading ? (
					<SkeletonQuizSubmissionDetails />
				) : (
					<>
						<h2>{selectedSubmission.studentName}'s Answers</h2>
						{quiz?.questions.map((q, qIdx) => {
							const studentAnswer =
								submissionDetails?.answers.find(
									(a) => a.questionId === q.id,
								);
							const isCorrect =
								studentAnswer?.selectedAnswerIndex ===
								q.correct_answer_index;

							const isWritten = q.type === 1 || q.type === "Written"; // Handling potential enum/string format

							return (
								<QuestionCard key={q.id}>
									<QuestionHeader>
										<strong>
											Question {qIdx + 1}: {q.title}
										</strong>
										<ScoreBadge>
											{isWritten ? (studentAnswer?.is_graded ? studentAnswer.score : "Pending") : (isCorrect ? q.points : 0)} /{" "}
											{q.points} Points
										</ScoreBadge>
									</QuestionHeader>

									{isWritten ? (
										<div>
											<p><strong>Student's Answer:</strong> {studentAnswer?.written_answer || "No answer provided"}</p>
											{q.model_answer && (
												<p style={{ color: '#666' }}><strong>Model Answer:</strong> {q.model_answer}</p>
											)}
											{studentAnswer?.ai_suggested_score !== null && studentAnswer?.ai_suggested_score !== undefined && (
												<p style={{ color: '#00796b' }}><strong>AI Suggested Score:</strong> {studentAnswer.ai_suggested_score}</p>
											)}
											<div style={{ marginTop: '15px', display: 'flex', alignItems: 'center', gap: '10px' }}>
												<label>Manual Grade:</label>
												<input
													type="number"
													min="0"
													max={q.points}
													value={manualGrades[q.id] !== undefined ? manualGrades[q.id] : (studentAnswer?.score || "")}
													onChange={(e) => handleGradeChange(q.id, e.target.value)}
													style={{ padding: '5px', width: '60px', borderRadius: '4px', border: '1px solid #ccc' }}
												/>
												<span>/ {q.points}</span>
												<button
													onClick={() => submitGrade(q.id, q.points)}
													disabled={isSavingGrade[q.id]}
													style={{ padding: '5px 10px', background: 'var(--color-primary)', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer' }}
												>
													{isSavingGrade[q.id] ? "Saving..." : "Save Grade"}
												</button>
											</div>
										</div>
									) : (
										q.answers.map((ans, aIdx) => {
										let statusColor = null;
										let statusBg = null;
										let icon = null;

										const isSelected =
											studentAnswer?.selectedAnswerIndex ===
											aIdx;
										const isCorrectAns =
											q.correct_answer_index === aIdx;

										if (isCorrectAns) {
											statusColor = "#4caf50";
											statusBg = "#e8f5e9";
											icon = faCheckCircle;
										} else if (
											isSelected &&
											!isCorrectAns
										) {
											statusColor = "#f44336";
											statusBg = "#ffebee";
											icon = faTimesCircle;
										}

										return (
											<AnswerOption
												key={ans.id}
												statusColor={statusColor}
												statusBg={statusBg}
											>
												<div style={{ width: "20px" }}>
													{isSelected && (
														<StatusIcon
															icon={
																icon ||
																(isCorrectAns
																	? faCheckCircle
																	: null)
															}
															color={
																statusColor ||
																"#333"
															}
														/>
													)}
												</div>
												<span>{ans.text}</span>
											</AnswerOption>
										);
									}))}
								</QuestionCard>
							);
						})}
					</>
				)}
			</Content>
		</Container>
	);
}
