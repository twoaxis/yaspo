import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faPlus, faSpinner, faClipboard } from "@fortawesome/free-solid-svg-icons";
import { useNavigate, useOutletContext } from "react-router-dom";
import EmptyState from "../../../../../common/notice/EmptyState";

const Wrapper = styled.div`
	height: 100vh;
	display: flex;
	flex-direction: column;
	width: calc(100% - 20px);
	margin-left: 20px;
	padding: 40px;
	box-sizing: border-box;
`;

const Title = styled.p`
	font-size: 30px;
	margin: 0;
`;

const Table = styled.div`
	border: 1px solid black;
	border-radius: 8px;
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

export default function AssignmentsDisplay() {
	const navigate = useNavigate();
	const { assignments, loading } = useOutletContext();

	return (
		<Wrapper>
			<TitleRow>
				<Title>Assignments</Title>

				<AddButton aria-label="Add Assignment" onClick={() => navigate("new")}>
					<FontAwesomeIcon icon={faPlus} />
				</AddButton>
			</TitleRow>

			<Table
				style={{
					border:
						!loading && assignments.length > 0
							? "1px solid black"
							: "none",
				}}
			>
				{loading && (
					<FontAwesomeIcon
						icon={faSpinner}
						spin
						size="3x"
						style={{ margin: "40px auto", display: "block" }}
					/>
				)}
				{!loading && assignments.length === 0 && (
					<EmptyState message="No assignments" icon={faClipboard} />
				)}
				{!loading &&
					assignments.map((a) => (
						<Row
							key={a.id}
							onClick={() => navigate(`${a.id}`)}
							style={{ cursor: "pointer" }}
						>
							<span>{a.title}</span>
							<span>{a.max_grade} marks</span>
							<span>
								{new Date(a.due_date).toLocaleDateString(
									"en-US",
									{
										weekday: "long",
									}
								)}
							</span>
						</Row>
					))}
			</Table>
		</Wrapper>
	);
}
