import SuccessNotice from "../../../../../common/notice/Success";
import Modal from "../../../../../common/prompts/Modal";
import Button from "../../../../../common/input/Button";
import ClassService from "../../../../../../services/class.service";
import { trackEvent } from "../../../../../../lib/analytics";
import { useNavigate, useParams } from "react-router-dom";
import { useState, useEffect } from "react";
import styled from "styled-components";
import ErrorNotice from "../../../../../common/notice/Error";

const Title = styled.p`
	margin-bottom: 20px;
	font-size: 26px;
`;
const FormGroup = styled.div`
	margin-bottom: 20px;
`;

const Label = styled.span`
	display: block;
	margin-bottom: 5px;
	color: #545454;
`;

const Input = styled.input`
	width: 300px;
	height: 35px;
	padding: 10px;
	font-size: 14px;
	border: 1px solid #545454;
	border-radius: 5px;
	margin-bottom: 20px;
	display: block;
`;

const DeleteText = styled.p`
	margin-top: 40px;
	color: var(--color-primary);
	cursor: pointer;
	font-size: 14px;
	&:hover {
		text-decoration: underline;
	}
`;

const InputErrorNotice = styled(ErrorNotice)`
	width: 300px;
	margin-top: 5px;
`;

const ModalErrorNotice = styled(ErrorNotice)`
	width: 100%;
	margin-top: 10px;
`;

const ModalTitle = styled.p`
	font-size: 24px;
	margin-bottom: 15px;
`;
const ModalText = styled.p`
	font-size: 15px;
	margin-bottom: 20px;
`;
const CenteredButton = styled.div`
	display: flex;
	justify-content: center;
	margin-top: 10px;
`;
const DeleteButton = styled(Button)`
	width: 100%;
	height: 40px;
`;

export default function InfoTab() {
	const { classId } = useParams();
	const navigate = useNavigate();
	const classService = new ClassService();

	const [className, setClassName] = useState("");
	const [initialClassName, setInitialClassName] = useState("");
	const [showModal, setShowModal] = useState(false);
	const [infoError, setInfoError] = useState("");
	const [infoSuccess, setInfoSuccess] = useState("");
	const [deleteError, setDeleteError] = useState("");
	const [pending, setPending] = useState(false);

	useEffect(() => {
		const fetchClass = async () => {
			try {
				const classes = await classService.getClasses();
				const currentClass = classes.find((c) => c.id === classId);
				if (currentClass) {
					setClassName(currentClass.name);
					setInitialClassName(currentClass.name);
				}
			} catch (error) {
				console.error("Failed to fetch class info", error);
			}
		};
		fetchClass();
	}, [classId]);

	const handleSaveChanges = async () => {
		setInfoError("");
		setInfoSuccess("");
		setPending(true);

		if (!className.trim()) {
			setInfoError("Class name is required.");
			setPending(false);
			return;
		}

		try {
			await classService.updateClass(classId, className);
			trackEvent("update_class_name", { name: className });
			setInfoSuccess("Class name updated successfully");
			setInitialClassName(className);
		} catch (error) {
			setInfoError(error.response?.data?.message || error.message || "Something went wrong.");
		} finally {
			setPending(false);
		}
	};

	const handleDeleteClass = async () => {
		setDeleteError("");
		setPending(true);

		try {
			await classService.deleteClass(classId);
			trackEvent("delete_class", { classId });
			setShowModal(false);
			navigate("/staff/classes");
		} catch (error) {
			setDeleteError(error.response?.data?.message || "Something went wrong.");
		} finally {
			setPending(false);
		}
	};

	return (
		<>
			<Title>Class Info</Title>
			<FormGroup>
				<Label>Class Name:</Label>
				<Input
					type="text"
					value={className}
					onChange={(e) => setClassName(e.target.value)}
					placeholder="Math 2025"
				/>

				{infoError && <InputErrorNotice>{infoError}</InputErrorNotice>}
				{infoSuccess && (
					<SuccessNotice style={{ width: "300px", marginTop: "5px" }}>
						{infoSuccess}
					</SuccessNotice>
				)}
			</FormGroup>

			<Button
				onClick={handleSaveChanges}
				disabled={className.trim() === initialClassName || pending || !className.trim()}
			>
				Save Changes
			</Button>

			<DeleteText onClick={() => setShowModal(true)}>
				Delete class permanently.
			</DeleteText>

			{showModal && (
				<Modal onDismiss={() => setShowModal(false)} width={500}>
					<ModalTitle>Permanently delete '{initialClassName}'?</ModalTitle>

					<ModalText>
						All assignments, quizzes, grade sheets and students associated with this class will be removed.
						This action cannot be undone.
					</ModalText>

					<CenteredButton>
						<DeleteButton onClick={handleDeleteClass} disabled={pending}>
							{pending ? "Deleting..." : "Delete Class"}
						</DeleteButton>
					</CenteredButton>

					{deleteError && <ModalErrorNotice>{deleteError}</ModalErrorNotice>}
				</Modal>
			)}
		</>
	);
}
