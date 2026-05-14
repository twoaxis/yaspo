import React, { useState, useEffect } from "react";
import styled from "styled-components";
import { useParams, useNavigate } from "react-router-dom";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faTrash, faEdit } from "@fortawesome/free-solid-svg-icons";
import QuizzesService from "../../../../../services/quizzes.service";
import { trackEvent } from "../../../../../lib/analytics";
import StudentService from "../../../../../services/student.service";
import StudentContext from "../../../../../context/StudentContext";
import Button from "../../../../common/input/Button";
import Modal from "../../../../common/prompts/Modal";
import { BaseSkeleton, ProfileListBody, ProfileListHeader, ProfileListItem, ProfileListItemContent, SkeletonAvatar, SkeletonLine } from "../../../../common/skeleton/Skeleton";

const Container = styled.div`
	padding: 40px 60px;
	width: 100%;
`;

const Header = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: flex-start;
	margin-bottom: 30px;
`;

const QuizInfo = styled.div`
	display: flex;
	flex-direction: column;
	gap: 10px;
`;

const Title = styled.h1`
	font-size: 32px;
	margin: 0;
	font-weight: 500;
`;

const Subtitle = styled.p`
	font-size: 16px;
	color: #888;
	margin: 0;
`;

const DatesText = styled.p`
	font-size: 16px;
	color: var(--color-primary);
	font-weight: 600;
	margin: 0;
`;

const ActionButtons = styled.div`
	display: flex;
	gap: 10px;
	align-items: center;
`;

const SummaryCards = styled.div`
	display: flex;
	gap: 20px;
	margin-top: 40px;
`;

const Card = styled.div`
	background-color: #f5f5f5;
	padding: 25px;
	border-radius: 12px;
	flex: 1;
	max-width: 350px;
`;

const CardTitle = styled.p`
	font-size: 18px;
	margin: 0 0 15px 0;
	color: #333;
`;

const CardValue = styled.p`
	font-size: 48px;
	font-weight: bold;
	margin: 0;
	color: var(--color-primary);

	span {
		font-size: 24px;
		color: #333;
		font-weight: normal;
	}
`;

const ViewButton = styled(Button)`
	background-color: var(--color-secondary);
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 8px;
	width: 150px;
	height: 34px;
	border-radius: 9px;
	font-size: 13px;

	&:nth-of-type(1) {
		background-color: var(--color-primary);
	}
`;

const DeleteButton = styled(Button)`
	width: 34px;
	height: 34px;
	padding: 0;
	border-radius: 8px;
	display: flex;
	align-items: center;
	justify-content: center;
	background-color: white;
	border: 1px solid #838383;
	cursor: pointer;
	color: #666;

	&:hover {
		color: #a31d1d;
		border-color: #a31d1d;
	}
`;

const ModalContent = styled.div`
	display: flex;
	flex-direction: column;
	gap: 20px;
	text-align: center;
`;

const ModalButtons = styled.div`
	display: flex;
	gap: 10px;
	justify-content: center;
`;

const LoadingOverlay = styled.div`
	width: 100%;
	height: 300px;
	display: flex;
	justify-content: center;
	align-items: center;
`;

export default function QuizDetailsPage() {
	const { id } = useParams();
	const navigate = useNavigate();
	const quizService = new QuizzesService();
	const studentService = new StudentService();
	const { students, setStudents } = React.useContext(StudentContext);

	const [quiz, setQuiz] = useState(null);
	const [submissions, setSubmissions] = useState([]);
	const [averageScore, setAverageScore] = useState(0);
	const [loading, setLoading] = useState(true);
	const [showDeleteModal, setShowDeleteModal] = useState(false);

	useEffect(() => {
		(async () => {
			try {
				const promises = [
					quizService.getQuiz(id),
					quizService.getSubmissions(id),
					quizService.getAverageScore(id),
				];

				if (!students || students.length === 0) {
					promises.push(
						studentService.getStudents().then((data) => {
							setStudents(data);
							return data;
						}),
					);
				}

				const [quizData, submissionsData, avgData] =
					await Promise.all(promises);

				setQuiz(quizData);
				setSubmissions(submissionsData);
				setAverageScore(avgData.averageScore || 0);
				setLoading(false);
			} catch (error) {
				console.error("Failed to fetch quiz details:", error);
				setLoading(false);
			}
		})();
	}, [id]);

	const handleDelete = async () => {
		try {
			await quizService.deleteQuiz(id);
			trackEvent("delete_quiz", { quiz_id: id });
			navigate("/staff/quizzes");
		} catch (error) {
			console.error("Failed to delete quiz:", error);
		}
	};

	const formatDate = (dateStr) => {
		if (!dateStr) return "";
		const date = new Date(dateStr);
		return date
			.toLocaleString("en-US", {
				day: "numeric",
				month: "numeric",
				year: "numeric",
				hour: "numeric",
				minute: "numeric",
				hour12: true,
			})
			.replace(",", "");
	};

	if (loading) {
		return (
			<ProfileListBody padding="40px 60px" width="100%">
				<ProfileListItem mb="10px">
					<ProfileListItemContent width="65%">
						<SkeletonLine
							width="15%"
							height="32px"
							rounded
							mb="0"
						/>
					</ProfileListItemContent>
					<BaseSkeleton
						width="150px"
						height="34px"
						mb="0"
						m="0 5px"
					/>
					<BaseSkeleton
						width="150px"
						height="34px"
						mb="0"
						m="0 5px"
					/>
					<BaseSkeleton
						width="32px"
						height="32px"
						mb="0"
						m="0 5px"
					/>
				</ProfileListItem>
				<SkeletonLine width="30%" height="20px" rounded mb="7px" />
				<SkeletonLine width="40%" height="24px" rounded mb="0" />
				<ProfileListItem mb="10px">
					<BaseSkeleton
							maxWidth="350px"
							height="144px"
							mb="0"
							m="40px 0"
					/>
					<BaseSkeleton
							maxWidth="350px"
							height="144px"
							mb="0"
							m="40px 20px"
					/>
				</ProfileListItem>
				
			</ProfileListBody>
		);
	}

	if (!quiz) return <div>Quiz not found.</div>;

	return (
		<Container>
			<Header>
				<QuizInfo>
					<Title>{quiz.title}</Title>
					<Subtitle>
						{quiz.questions?.length || 0} Questions /{" "}
						{quiz.total_points} Points
					</Subtitle>
					<DatesText>
						From {formatDate(quiz.starts_at)} to{" "}
						{formatDate(quiz.ends_at)}
					</DatesText>
				</QuizInfo>
				<ActionButtons>
					{quiz.is_published ? (
						<>
							<ViewButton onClick={() => navigate(`submissions`)}>
								View Submissions
							</ViewButton>
							<ViewButton onClick={() => navigate(`questions`)}>
								View Questions
							</ViewButton>
						</>
					) : (
						<ViewButton onClick={() => navigate(`edit`)}>
							<FontAwesomeIcon icon={faEdit} /> Edit
						</ViewButton>
					)}
					<DeleteButton onClick={() => setShowDeleteModal(true)} aria-label="Delete quiz">
						<FontAwesomeIcon icon={faTrash} />
					</DeleteButton>
				</ActionButtons>
			</Header>

			<SummaryCards>
				<Card>
					<CardTitle>Total Submissions</CardTitle>
					<CardValue>
						{submissions.length}
						<span>/{students?.length || 0}</span>
					</CardValue>
				</Card>
				<Card>
					<CardTitle>Average Score</CardTitle>
					<CardValue>
						{Math.round(averageScore)}
						<span>/{quiz.total_points}</span>
					</CardValue>
				</Card>
			</SummaryCards>

			{showDeleteModal && (
				<Modal onDismiss={() => setShowDeleteModal(false)}>
					<ModalContent>
						<h2>Delete Quiz</h2>
						<p>
							Are you sure you want to delete this quiz? This
							action cannot be undone.
						</p>
						<ModalButtons>
							<Button
								onClick={() => setShowDeleteModal(false)}
								style={{ backgroundColor: "#ccc" }}
							>
								Cancel
							</Button>
							<Button
								onClick={handleDelete}
								style={{
									backgroundColor: "var(--color-primary)",
								}}
							>
								Delete
							</Button>
						</ModalButtons>
					</ModalContent>
				</Modal>
			)}
		</Container>
	);
}
