import { useEffect, useState } from "react";
import styled from "styled-components";
import { useNavigate } from "react-router-dom";
import AssignmentService from "../../../../../../../services/assignment.service";
import EmptyState from "../../../../../../common/notice/EmptyState";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faClipboard, faSpinner } from "@fortawesome/free-solid-svg-icons";

const assignmentService = new AssignmentService();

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
    margin-top: 25px;
`;

const Row = styled.div`
    display: grid;
    grid-template-columns: 2fr 1fr 1fr 1fr;
    font-size: 14px;
    border-bottom: 1px solid black;
    cursor: pointer;

    &:last-child {
        border-bottom: none;
    }

    > span {
        padding: 14px 20px;
        display: flex;
        align-items: center;
    }
`;

const Status = styled.span`
    font-weight: bold;
    justify-content: flex-end;
    color: ${props => props.color};
`;

export default function AssignmentsPage() {
    const [assignments, setAssignments] = useState([]);
    const [loading, setLoading] = useState(true);
    const navigate = useNavigate();

    useEffect(() => {
        (async () => {
            try {
                const data = await assignmentService.getAssignments();
                setAssignments(data);
            } catch (e) {
                console.error(e);
            } finally {
                setLoading(false);
            }
        })();
    }, []);

        const getStatus = (assignment) => {
        if (assignment.submitted) {
            if (assignment.grade !== null && assignment.grade !== undefined) {
                return { text: `Graded: ${assignment.grade} / ${assignment.max_grade}`, color: "#107c10" };
            }
            return { text: "Turned In", color: "#107c10" }; // Green
        }
        const due = new Date(assignment.due_date);
        if (due < new Date()) {
            return { text: "Missed", color: "#d92b2b" }; // Red
        }
        return { text: "Not submitted", color: "black" };
    };

    return (
        <Wrapper>
            <Title>Assignments</Title>

            <Table style={{ border: !loading && assignments.length > 0 ? "1px solid black" : "none" }}>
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
                {!loading && assignments.map((a) => {
                    const status = getStatus(a);
                    return (
                        <Row key={a.id} onClick={() => navigate(`${a.id}`)}>
                            <span>{a.title}</span>
                            <span>{a.max_grade} marks</span>
                            <span>
                                Due {new Date(a.due_date).toLocaleDateString("en-US", { weekday: "long" })}
                            </span>
                            <Status color={status.color}>{status.text}</Status>
                        </Row>
                    );
                })}
            </Table>
        </Wrapper>
    );
}
