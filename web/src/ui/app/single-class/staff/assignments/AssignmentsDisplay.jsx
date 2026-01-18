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
  margin-bottom: 25px;
`;

const Table = styled.div`
  display: flex;
  flex-direction: column;
  gap: 16px;
`;

const HeaderRow = styled.div`
  display: grid;
  grid-template-columns: 2fr 1.5fr 1.5fr 1fr;
  font-size: 16px;
  color: black;
  margin-bottom: 10px;
`;

const Row = styled.div`
  display: grid;
  grid-template-columns: 2fr 1.5fr 1.5fr 1fr;
  background: var(--color-background);
  border-radius: 10px;
  padding: 0;
  border: 1px solid #dedede;
  font-size: 14px;

  > span {
	padding: 20px;
	border-right: 1px solid #dedede;
	display: flex;
	align-items: center;
  }
  > span:last-child {
	border-right: none;
  }
`;

const Status = styled.span`
  font-size: 14px;
  font-weight: 500;
  color: black;
`;

const Actions = styled.div`
  display: flex;
  justify-content: flex-end;
  margin-top: 40px;
`;

const SpecifiedButton = styled(Button)`
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
`;
export default function AssignmentsDisplay({ onNew }) {
  return (
	<Wrapper>
		<Title>Assignments</Title>

		<Table>
			<HeaderRow>
			<span>Assignment Name</span>
			<span>Deadline</span>
			<span>Submissions</span>
			<span>Status</span>
			</HeaderRow>

			<Row>
			<span>Algebra Worksheet 1</span>
			<span>Due: Aug 10, 2025</span>
			<span>18 / 25 students</span>
			<Status>Done</Status>
			</Row>

			<Row>
			<span>Geometry Assignment</span>
			<span>Due: Sept 15, 2025</span>
			<span>10 / 25 students</span>
			<Status>In progress</Status>
			</Row>

			<Row>
			<span>Calculus Problem Set</span>
			<span>Due: Sept 12, 2025</span>
			<span>25 / 25 students</span>
			<Status>Done</Status>
			</Row>

			<Row>
			<span>Algebra Worksheet 2</span>
			<span>Due: Sept 20, 2025</span>
			<span>5 / 25 students</span>
			<Status>Coming Up</Status>
			</Row>

			<Row>
			<span>Algebra Worksheet 3</span>
			<span>Due: Sept 25, 2025</span>
			<span>16 / 25 students</span>
			<Status>Coming Up</Status>
			</Row>

			<Row>
			<span>Math Project</span>
			<span>Due: Oct 1, 2025</span>
			<span>3 / 25 students</span>
			<Status>In progress</Status>
			</Row>
		</Table>

		<Actions>
			<SpecifiedButton onClick={onNew}>
			<FontAwesomeIcon icon={faPlus} size={18}/>
			New Assignment
			</SpecifiedButton>
		</Actions>
	</Wrapper>
  );
}
