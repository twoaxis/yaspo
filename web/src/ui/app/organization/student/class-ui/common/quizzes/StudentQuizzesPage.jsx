import { useEffect, useState, useMemo } from "react";
import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faClipboardList,
	faCheckCircle,
	faClock,
} from "@fortawesome/free-solid-svg-icons";
import { useNavigate } from "react-router-dom";
import QuizzesService from "../../../../../../../services/quizzes.service";
import EmptyState from "../../../../../../common/notice/EmptyState";
import { SkeletonGrid } from "../../../../../../common/skeleton/Skeleton";
import Button from "../../../../../../common/input/Button";
import StartQuizButton from "./StartQuizButton";

const Page = styled("section")`
	width: 100%;
	min-height: 100vh;
`;

const Container = styled("div")`
	width: calc(100% - 20px);
	margin-left: 20px;
	padding: 40px;
	box-sizing: border-box;
`;

const Header = styled("div")`
	display: flex;
	align-items: center;
	justify-content: space-between;
	margin-bottom: 18px;
`;

const Title = styled("p")`
	font-size: 30px;
	margin-bottom: 5px;
`;

const SectionTitle = styled("h3")`
	font-size: 20px;
	margin-top: 30px;
	margin-bottom: 15px;
	color: #333;
`;

const Grid = styled("div")`
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
	gap: 20px;
`;

const Card = styled("div")`
	background: white;
	border: 1px solid var(--color-border);
	border-radius: 8px;
	padding: 20px;
	display: flex;
	flex-direction: column;
	justify-content: space-between;
	box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
	transition: transform 0.2s;

	&:hover {
		transform: translateY(-2px);
		box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
	}
`;

const CardTitle = styled("h4")`
	font-size: 18px;
	margin-bottom: 10px;
	color: var(--color-primary);
`;

const CardInfo = styled("div")`
	display: flex;
	align-items: center;
	gap: 10px;
	color: #666;
	font-size: 14px;
	margin-bottom: 20px;
`;

export default function StudentQuizzesPage() {
	const quizService = new QuizzesService();
	const navigate = useNavigate();

	const [pending, setPending] = useState(true);
	const [quizzes, setQuizzes] = useState([]);
	const [error, setError] = useState(false);

	useEffect(() => {
		(async () => {
			try {
				const allQuizzes = await quizService.getQuizzes();
				const publishedQuizzes = allQuizzes.filter(
					(q) => q.is_published,
				);
				setQuizzes(publishedQuizzes);
			} catch (e) {
				console.error(e);
				setError(true);
			} finally {
				setPending(false);
			}
		})();
	}, []);

	const { upcomingQuizzes, completedQuizzes, missedQuizzes } = useMemo(() => {
		const now = new Date();
		const upcoming = [];
		const completed = [];
		const missed = [];

		quizzes.forEach((q) => {
			if (q.has_taken) {
				completed.push(q);
			} else if (new Date(q.ends_at) > now) {
				upcoming.push(q);
			} else {
				missed.push(q);
			}
		});

		return {
			upcomingQuizzes: upcoming,
			completedQuizzes: completed,
			missedQuizzes: missed,
		};
	}, [quizzes]);

	if (pending)
		return (
			<Page>
				<Container>
					<Header>
						<Title>Quizzes</Title>
					</Header>
					<SkeletonGrid count={6} />
				</Container>
			</Page>
		);
	if (error)
		return (
			<EmptyState
				message="Error loading quizzes"
				icon={faClipboardList}
			/>
		);

	return (
		<Page>
			<Container>
				<Header>
					<Title>Quizzes</Title>
				</Header>

				{quizzes.length === 0 && (
					<EmptyState
						message="No quizzes available"
						icon={faClipboardList}
					/>
				)}

				{upcomingQuizzes.length > 0 && (
					<>
						<SectionTitle>Upcoming Quizzes</SectionTitle>
						<Grid>
							{upcomingQuizzes.map((quiz) => (
								<Card key={quiz.id}>
									<div>
										<CardTitle>{quiz.title}</CardTitle>
										<CardInfo>
											<FontAwesomeIcon
												icon={faCheckCircle}
											/>
											{quiz.questions_count} Questions
										</CardInfo>
									</div>
									<StartQuizButton quiz={quiz} />
								</Card>
							))}
						</Grid>
					</>
				)}

				{completedQuizzes.length > 0 && (
					<>
						<SectionTitle>Completed Quizzes</SectionTitle>
						<Grid>
							{completedQuizzes.map((quiz) => (
								<Card key={quiz.id}>
									<div>
										<CardTitle>{quiz.title}</CardTitle>
										<CardInfo>
											<FontAwesomeIcon
												icon={faCheckCircle}
											/>
											{quiz.questions_count} Questions
										</CardInfo>
									</div>
									<Button
										onClick={() => {
											const classId = quiz.classId || quiz.class_id;
											navigate(`/student/classes/${classId}/quizzes/${quiz.id}/result`)
										}}
										style={{ backgroundColor: "#555" }}
									>
										View Results
									</Button>
								</Card>
							))}
						</Grid>
					</>
				)}

				{missedQuizzes.length > 0 && (
					<>
						<SectionTitle>Missed Quizzes</SectionTitle>
						<Grid>
							{missedQuizzes.map((quiz) => (
								<Card key={quiz.id}>
									<div>
										<CardTitle>{quiz.title}</CardTitle>
										<CardInfo>
											<FontAwesomeIcon
												icon={faCheckCircle}
											/>
											{quiz.questions_count} Questions
										</CardInfo>
									</div>
									<StartQuizButton quiz={quiz} />
								</Card>
							))}
						</Grid>
					</>
				)}
			</Container>
		</Page>
	);
}
