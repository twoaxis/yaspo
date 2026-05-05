import EmptyState from "../../../../common/notice/EmptyState";
import { faFile, faPlus } from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { useNavigate } from "react-router-dom";
import QuizzesService from "../../../../../services/quizzes.service";
import { useEffect, useState } from "react";
import { ProfileListBody, SkeletonTable } from "../../../../common/skeleton/Skeleton";

const Container = styled.div`
	padding: 40px 60px;
	width: 100%;
	height: 100%;
`;
const Title = styled.p`
	font-size: 30px;
`;
const Content = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: center;
`;
const List = styled.ul`
	border: solid 1px black;
	border-radius: 10px;
	list-style: none;
	margin-top: 20px;
`;
const ListItem = styled.li`
	display: block;
	font-size: 18px;
	padding: 15px 30px;
	border-bottom: solid 1px black;
	cursor: pointer;
	text-decoration: none;
	color: black;
	&:last-child {
		border-bottom: none;
	}
`;

const SpecifiedButton = styled(Button)`
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 8px;
	width: 34px;
	height: 34px;
	border-radius: 9px;
`;
const FaSpinner = styled(FontAwesomeIcon)`
	display: flex;
	margin: 40px auto;

	width: 50px;
	height: 50px;
`;
export default function Quizzes() {
	const navigate = useNavigate();
	const [quizzes, setQuizzes] = useState([]);
	const [loading, setloading] = useState(true);
	const quizzesService = new QuizzesService();

	useEffect(() => {
		(async () => {
			try {
				const data = await quizzesService.getQuizzes();
				setQuizzes(data);
				setloading(false);
			} catch (error) {
				console.error("Failed to fetch quizzes:", error);
			}
		})();
	}, []);
	return (
		<>
			<Container>
				<Content>
					<Title>Quizzes</Title>
					<SpecifiedButton onClick={() => navigate(`create`)}>
						<FontAwesomeIcon icon={faPlus} size={18} />
					</SpecifiedButton>
				</Content>

				{loading && (
					<ProfileListBody padding="20px 0">
						<SkeletonTable rows={13} />
					</ProfileListBody>
				)}
				{quizzes.length === 0 ? (
					<EmptyState message="No quizzes available" icon={faFile} />
				) : (
					<List>
						{quizzes.map((quiz) => (
							<ListItem
								key={quiz.id}
								onClick={() => navigate(`${quiz.id}`)}
							>
								{quiz.title}
							</ListItem>
						))}
					</List>
				)}
			</Container>
		</>
	);
}
