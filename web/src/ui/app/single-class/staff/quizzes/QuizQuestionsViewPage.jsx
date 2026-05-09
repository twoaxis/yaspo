import React, { useState, useEffect } from "react";
import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faSpinner, faCheckCircle } from "@fortawesome/free-solid-svg-icons";
import QuizzesService from "../../../../../services/quizzes.service";
import { useParams, useNavigate } from "react-router-dom";
import Button from "../../../../common/input/Button";
import { SkeletonQuizQuestions } from "../../../../common/skeleton/Skeleton";

const Container = styled.div`
	display: flex;
	width: 100%;
	height: 100%;
`;

const QuestionContent = styled.div`
	flex: 3;
	display: flex;
	align-items: center;
	padding: 20px 0;
	flex-direction: column;
	overflow-y: auto;
`;

const QuestionDiv = styled.div`
	width: 90%;
	background-color: #f9f9f9;
	margin: 10px;
	padding: 25px;
	border-radius: 12px;
	border: 1px solid #eee;
`;

const QuestionText = styled.h3`
	margin-bottom: 20px;
	font-weight: 500;
`;

const OptionRow = styled.div`
	display: flex;
	gap: 15px;
	align-items: center;
	padding: 12px;
	border-radius: 8px;
	margin-bottom: 8px;
	background-color: ${(props) => (props.isCorrect ? "#e8f5e9" : "white")};
	border: 1px solid ${(props) => (props.isCorrect ? "#4caf50" : "#eee")};
`;

const InfoSidebar = styled.div`
	flex: 2;
	background-color: var(--color-background-secondary);
	padding: 30px;
	display: flex;
	flex-direction: column;
	border-left: 1px solid #eee;
`;

const MetaTitle = styled.h1`
	font-weight: 300;
	font-size: 32px;
	margin-bottom: 20px;
`;

const Label = styled.p`
	font-size: 14px;
	color: #888;
	margin-bottom: 5px;
`;

const Value = styled.p`
	font-size: 18px;
	margin-bottom: 20px;
	font-weight: 500;
`;

const StatusBadge = styled.div`
	background-color: #e3f2fd;
	color: #1976d2;
	padding: 8px 15px;
	border-radius: 20px;
	font-size: 14px;
	display: inline-block;
	margin-bottom: 30px;
	width: fit-content;
`;

const LoadingOverlay = styled.div`
	width: 100%;
	height: 100%;
	display: flex;
	justify-content: center;
	align-items: center;
`;

export default function QuizQuestionsViewPage() {
	const { id } = useParams();
	const navigate = useNavigate();
	const quizService = new QuizzesService();

	const [loading, setLoading] = useState(true);
	const [quiz, setQuiz] = useState(null);

	useEffect(() => {
		(async () => {
			try {
				const data = await quizService.getQuiz(id);
				setQuiz(data);
				setLoading(false);
			} catch (error) {
				console.error("Failed to fetch quiz:", error);
				setLoading(false);
			}
		})();
	}, [id]);

	const formatDate = (dateStr) => {
		if (!dateStr) return "Not set";
		return new Date(dateStr).toLocaleString();
	};

	if (loading) {
		return <SkeletonQuizQuestions />;
	}

	if (!quiz) return <div>Quiz not found.</div>;

	return (
		<Container>
			<QuestionContent>
				<h2 style={{ marginBottom: "20px", width: "90%" }}>
					Quiz Questions
				</h2>
				{quiz.questions.map((q, index) => (
					<QuestionDiv key={q.id}>
						<QuestionText>
							{index + 1}. {q.title}
						</QuestionText>

						{q.answers.map((ans, idx) => (
							<OptionRow
								key={ans.id}
								isCorrect={idx === q.correct_answer_index}
							>
								<div style={{ width: "24px" }}>
									{idx === q.correct_answer_index && (
										<FontAwesomeIcon
											icon={faCheckCircle}
											color="#4caf50"
										/>
									)}
								</div>
								<span>{ans.text}</span>
							</OptionRow>
						))}

						<p
							style={{
								marginTop: "15px",
								fontSize: "14px",
								color: "#666",
							}}
						>
							Points: {q.points}
						</p>
					</QuestionDiv>
				))}
			</QuestionContent>

			<InfoSidebar>
				<MetaTitle>{quiz.title}</MetaTitle>
				<StatusBadge>Published & Live</StatusBadge>

				<Label>Total Questions</Label>
				<Value>{quiz.questions.length}</Value>

				<Label>Total Points</Label>
				<Value>{quiz.total_points}</Value>

				<Label>Time Limit</Label>
				<Value>{quiz.time_limit_in_minutes} minutes</Value>

				<Label>Starts At</Label>
				<Value>{formatDate(quiz.starts_at)}</Value>

				<Label>Ends At</Label>
				<Value>{formatDate(quiz.ends_at)}</Value>

				<div style={{ marginTop: "auto" }}>
					<Button
						onClick={() => navigate(`/staff/quizzes/${id}`)}
						style={{ width: "100%" }}
					>
						Back to Details
					</Button>
				</div>
			</InfoSidebar>
		</Container>
	);
}
