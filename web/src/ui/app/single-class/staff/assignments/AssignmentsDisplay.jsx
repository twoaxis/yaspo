import styled from "styled-components";
import Button from "../../../../common/input/Button";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faPlus } from "@fortawesome/free-solid-svg-icons";

const Wrapper = styled.div`
	padding: 40px 60px;
	height: 100vh;
	display: flex;
	flex-direction: column;
`;

const Title = styled.p`
	font-size: 30px;
	margin: 0;
`;

const Table = styled.div`
	border: 1px solid black;
	border-radius: 8px;
	overflow: hidden;
`;

const Row = styled.div`
	display: grid;
	grid-template-columns: 2.5fr 1fr 1fr;
	font-size: 14px;
	border-bottom: 1px solid black;

	&:last-child {
		border-bottom: none;
	}

	> span {
		padding: 14px 20px;
		display: flex;
		align-items: center;
	}
`;

const TitleRow = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 25px;
`;

const AddButton = styled("button")`
	width: 34px;
	height: 34px;
	border-radius: 9px;
	border: 1px solid var(--color-border);
	background: var(--color-primary);
	color: white;
	display: grid;
	place-items: center;
	cursor: pointer;
`;

export default function AssignmentsDisplay({
	assignments,
	onNew,
	studentsCount,
}) {
	return (
		<Wrapper>
			<TitleRow>
				<Title>Assignments</Title>

				<AddButton type="button" onClick={onNew}>
					<FontAwesomeIcon icon={faPlus} />
				</AddButton>
			</TitleRow>

			<Table>
				{assignments.map((a) => (
					<Row key={a.id}>
						<span>{a.title}</span>
						<span>{a.max_grade} marks</span>
						<span>
							{new Date(a.due_date).toLocaleDateString("en-US", {
								weekday: "long",
							})}
						</span>
					</Row>
				))}
			</Table>
		</Wrapper>
	);
}
