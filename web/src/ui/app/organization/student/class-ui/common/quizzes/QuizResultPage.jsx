import { useEffect, useState } from "react";
import styled from "styled-components";
import { useParams, useNavigate, useLocation } from "react-router-dom";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faArrowLeft } from "@fortawesome/free-solid-svg-icons";
import QuizzesService from "../../../../../../../services/quizzes.service";
import Button from "../../../../../../common/input/Button";
import EmptyState from "../../../../../../common/notice/EmptyState";
import { trackEvent } from "../../../../../../../lib/analytics";
import { SkeletonQuizResult } from "../../../../../../common/skeleton/Skeleton";

const Page = styled("div")`
	width: 100%;
	padding: 40px;
	box-sizing: border-box;
`;

const Title = styled("h2")`
	font-size: 30px;
	margin-bottom: 10px;
	color: #333;
`;

const Subtitle = styled("p")`
	color: #888;
	margin-bottom: 30px;
	font-size: 16px;
`;

const ResultCard = styled("div")`
	background: #f5f5f5;
	border-radius: 12px;
	padding: 30px;
	display: flex;
	align-items: center;
	gap: 40px;
	max-width: 800px;
	margin-bottom: 30px;
`;

const CircleContainer = styled("div")`
	width: 150px;
	height: 150px;
	border-radius: 50%;
	border: 10px solid #ddd;
	border-top-color: var(--color-primary);
	border-right-color: var(--color-primary);
	border-bottom-color: var(--color-primary);
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	background: white;
	box-shadow: 0 4px 10px rgba(0, 0, 0, 0.05);
	position: relative;
`;

const PercentageText = styled("span")`
	font-size: 32px;
	font-weight: bold;
	color: #333;
`;

const StatusText = styled("span")`
	font-size: 14px;
	font-weight: 600;
	color: #333;
	margin-top: 5px;
`;

const ScoreDetails = styled("div")`
	flex: 1;
`;

const ScoreTitle = styled("h3")`
	font-size: 24px;
	margin-bottom: 10px;
	color: #333;
`;

const ScoreMessage = styled("p")`
	color: #666;
	line-height: 1.5;
`;

const BackButton = styled(Button)`
	background: var(--color-primary);
	color: white;
	display: flex;
	align-items: center;
	gap: 10px;

	&:hover {
		opacity: 0.9;
	}
`;

export default function QuizResultPage() {
	const { id } = useParams();
	const navigate = useNavigate();
	const location = useLocation();
	const quizService = new QuizzesService();

	const [loading, setLoading] = useState(true);
	const [result, setResult] = useState(null);
	const [error, setError] = useState(false);

	useEffect(() => {
		if (location.state && location.state.result) {
			setResult(location.state.result);
			trackEvent("view_quiz_result", { quiz_id: id });
			setLoading(false);
			return;
		}

		const fetchScore = async () => {
			try {
				const data = await quizService.getQuizScore(id);
				setResult(data);
				trackEvent("view_quiz_result", { quiz_id: id });
			} catch (err) {
				console.error("Failed to fetch score", err);
				setError(true);
			} finally {
				setLoading(false);
			}
		};
		fetchScore();
	}, [id, location.state]);

	if (loading)
		return (
			<Page>
				<SkeletonQuizResult />
			</Page>
		);

	if (error || !result) {
		return (
			<Page>
				<EmptyState message="Could not load quiz results." />
				<BackButton
					onClick={() => navigate("../", { relative: "path" })}
					style={{ marginTop: "20px" }}
				>
					<FontAwesomeIcon icon={faArrowLeft} /> Back To Quizzes
				</BackButton>
			</Page>
		);
	}

	const hasScore = result.score !== null && result.score !== undefined;
	const percentage =
		hasScore && result.total_points > 0
			? Math.round((result.score / result.total_points) * 100)
			: 0;
	const isPassed = percentage >= 50;

	const circleStyle = {
		background: `conic-gradient(var(--color-primary) ${percentage * 3.6}deg, #ddd 0deg)`,
	};

	return (
		<Page>
			<Title>Quiz Result</Title>
			<Subtitle>
				{!hasScore 
					? "Your answers have been submitted."
					: isPassed
					? "Great Job! You've successfully completed this quiz"
					: "Keep practicing! You can do better next time."}
			</Subtitle>

			<ResultCard>
				{hasScore ? (
					<>
						<div
							style={{
								position: "relative",
								width: "150px",
								height: "150px",
								borderRadius: "50%",
								background: circleStyle,
								display: "flex",
								alignItems: "center",
								justifyContent: "center",
							}}
						>
							<div
								style={{
									width: "130px",
									height: "130px",
									borderRadius: "50%",
									background: "white",
									display: "flex",
									flexDirection: "column",
									alignItems: "center",
									justifyContent: "center",
								}}
							>
								<PercentageText>{percentage}%</PercentageText>
								<StatusText>
									{isPassed ? "Passed" : "Failed"}
								</StatusText>
							</div>
						</div>

						<ScoreDetails>
							<ScoreTitle>
								Final Score: {result.score} / {result.total_points}
							</ScoreTitle>
							{result.needsManualGrading && (
								<p style={{ color: "orange", fontWeight: "bold", marginTop: "-5px", marginBottom: "15px" }}>
									Pending Manual Grading
								</p>
							)}
							<ScoreMessage>
								{isPassed
									? "You have demonstrated a good understanding of the material."
									: "Review the material and try again to improve your score."}
							</ScoreMessage>
						</ScoreDetails>
					</>
				) : (
					<ScoreDetails>
						<ScoreTitle>Grades Hidden</ScoreTitle>
						<ScoreMessage>
							Your educator has chosen to hide the results for this quiz.
							Your score will be released later.
						</ScoreMessage>
					</ScoreDetails>
				)}
			</ResultCard>

			<BackButton onClick={() => navigate("../", { relative: "path" })}>
				<FontAwesomeIcon icon={faArrowLeft} /> Back To Quizzes
			</BackButton>
		</Page>
	);
}
