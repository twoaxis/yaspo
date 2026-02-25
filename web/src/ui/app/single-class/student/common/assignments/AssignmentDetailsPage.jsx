import { useEffect, useState, useRef } from "react";
import styled from "styled-components";
import { useParams, useNavigate } from "react-router-dom";
import AssignmentService from "../../../../../../services/assignment.service";
import Button from "../../../../../common/input/Button";
import Modal from "../../../../../common/prompts/Modal";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faFile } from "@fortawesome/free-solid-svg-icons";

const assignmentService = new AssignmentService();

const Wrapper = styled.div`
	padding: 40px 60px;
	width: 100%;
`;

const Header = styled.div`
	display: flex;
	align-items: center;
	justify-content: space-between;
	margin-bottom: 10px;
`;

const Title = styled.p`
	font-size: 30px;
	margin: 0;
`;

const Points = styled.p`
	font-size: 14px;
	color: #777;
	margin: 10px 0 20px;
`;

const Description = styled.p`
	line-height: 1.7;
	color: #333;
	margin-bottom: 30px;
`;

const StatusText = styled.span`
	font-weight: bold;
	color: ${props => props.color};
    font-size: 14px;
`;

const TurnInButton = styled(Button)`
    background: var(--color-primary);
`;

const ModalContent = styled.div`
    display: flex;
    flex-direction: column;
    align-items: center;
    text-align: center;
`;

const ModalTitle = styled.h2`
    margin-bottom: 30px;
    font-weight: 400;
`;

const FileUploadBox = styled.div`
    border: 1px solid #ccc;
    border-radius: 8px;
    width: 300px;
    height: 200px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    cursor: pointer;
    margin-bottom: 20px;

    &:hover {
        background: #f9f9f9;
    }
`;

const FileInfo = styled.p`
    font-size: 12px;
    color: #777;
    margin-top: 10px;
`;

const ModalButton = styled(Button)`
    background: var(--color-primary);
    width: 100%;
    margin-top: 10px;

    &:disabled {
        background: #ccc;
        cursor: not-allowed;
    }
`;

export default function AssignmentDetailsPage() {
    const { id } = useParams();
    const navigate = useNavigate();
    const [assignment, setAssignment] = useState(null);
    const [loading, setLoading] = useState(true);
    const [showModal, setShowModal] = useState(false);
    const [selectedFile, setSelectedFile] = useState(null);
    const [submitting, setSubmitting] = useState(false);

    const fileInputRef = useRef(null);

    useEffect(() => {
        loadAssignment();
    }, [id]);

    const loadAssignment = async () => {
        try {
            const data = await assignmentService.getAssignments();
            const found = data.find(a => a.id === id);
            setAssignment(found);
        } catch (e) {
            console.error(e);
        } finally {
            setLoading(false);
        }
    };

    const handleFileSelect = (e) => {
        if (e.target.files && e.target.files[0]) {
            const file = e.target.files[0];

            // Check size (10MB)
            if (file.size > 10 * 1024 * 1024) {
                alert("File is too large. Max 10MB.");
                return;
            }

            let fixedType = file.type;
            // Fix type for zip/pdf if browser gets it wrong or different
            if (file.name.endsWith(".zip")) {
                fixedType = "application/zip";
            } else if (file.name.endsWith(".pdf")) {
                 fixedType = "application/pdf";
            }

            // Check type (after fix)
            if (fixedType !== "application/pdf" && fixedType !== "application/zip") {
                alert("Only PDF and ZIP files are allowed.");
                return;
            }

            // Create a new File object with the correct type if it differs
            if (fixedType !== file.type) {
                const newFile = new File([file], file.name, { type: fixedType });
                setSelectedFile(newFile);
            } else {
                setSelectedFile(file);
            }
        }
    };

    const handleSubmit = async () => {
        if (!selectedFile) return;
        setSubmitting(true);
        try {
            await assignmentService.submitAssignment(id, selectedFile);
            setShowModal(false);
            loadAssignment(); // Refresh to update status
        } catch (e) {
            console.error(e);
            alert("Failed to submit assignment.");
        } finally {
            setSubmitting(false);
        }
    };

    if (loading) return <p>Loading...</p>;
    if (!assignment) return <p>Assignment not found</p>;

    const due = new Date(assignment.due_date);
    const isMissed = !assignment.submitted && due < new Date();
    const isTurnedIn = assignment.submitted;
    const canTurnIn = !assignment.submitted && !isMissed;

    return (
        <Wrapper>
            <Header>
                <Title>{assignment.title}</Title>
                <div>
                    {isTurnedIn && <StatusText color="#107c10">Turned In</StatusText>}
                    {isMissed && <StatusText color="#d92b2b">Missed</StatusText>}
                    {canTurnIn && (
                        <TurnInButton onClick={() => setShowModal(true)}>
                            Turn in
                        </TurnInButton>
                    )}
                </div>
            </Header>

            <Points>{assignment.max_grade} Points</Points>

            <Description>{assignment.description}</Description>

            {showModal && (
                <Modal width={600} onDismiss={() => setShowModal(false)}>
                    <ModalContent>
                        <ModalTitle>Turn In an Assignment</ModalTitle>

                        <input
                            type="file"
                            ref={fileInputRef}
                            style={{ display: "none" }}
                            onChange={handleFileSelect}
                            accept=".pdf,.zip,application/pdf,application/zip"
                        />

                        <FileUploadBox onClick={() => fileInputRef.current.click()}>
                            <FontAwesomeIcon icon={faFile} size="3x" />
                            {selectedFile ? (
                                <p>{selectedFile.name}</p>
                            ) : (
                                <>
                                    <p style={{ fontWeight: "bold", margin: "10px 0 0" }}>Attach File</p>
                                    <FileInfo>Max 10MB. ZIP or PDF only</FileInfo>
                                </>
                            )}
                        </FileUploadBox>

                        <ModalButton onClick={handleSubmit} disabled={!selectedFile || submitting}>
                            {submitting ? "Submitting..." : "Turn In"}
                        </ModalButton>
                    </ModalContent>
                </Modal>
            )}
        </Wrapper>
    );
}
