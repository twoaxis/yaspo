import SuccessNotice from "../../../../common/notice/Success";
import Modal from "../../../../common/prompts/Modal";
import { WrongPasswordError } from "../../../../../errors/tenant.errors";
import UserContext from "../../../../../context/UserContext";
import Button from "../../../../common/input/Button";
import TenantService from "../../../../../services/tenant.service";
import { trackEvent } from "../../../../../lib/analytics";
import { useNavigate } from "react-router-dom";
import { useContext,useState } from "react";
import styled from "styled-components";
import ErrorNotice from "../../../../common/notice/Error";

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
const PasswordInput = styled.input`
	width: 100%;
	padding: 10px;
	margin-top: 10px;
	border: 1px solid #ccc;
	border-radius: 6px;
	font-size: 14px;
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
	const { user, setUser } = useContext(UserContext);
	const isOrg = user?.tenant?.type === "ORGANIZATION";
	const [className, setClassName] = useState(user?.tenant?.name || "");
	const [showModal, setShowModal] = useState(false);
	const [password, setPassword] = useState("");
	const [infoError, setInfoError] = useState("");
	const [infoSuccess, setInfoSuccess] = useState("");
	const [deleteError, setDeleteError] = useState("");
	const [pending , setPending]=useState(false);
	const tenantService = new TenantService();
	const navigate = useNavigate();

	const handleSaveChanges = async () => {
		setInfoError("");
		setInfoSuccess("");
	setPending(true);

		if (!className.trim()) {
			setInfoError("Class name is required.");
			return;
		}

		try {
			await tenantService.updateClassName(className);
			trackEvent("update_tenant_name", { name: className });
			setInfoSuccess(`${isOrg ? "Organization" : "Class"} name updated successfully`);
			setUser({
				...user,
				tenant: {
					...user.tenant,
					name: className,
				},
			});
		} catch (error) {
			setInfoError(error.message || "Something went wrong.");
		}finally{
		setPending(false);
	}
	};

	const handleDeleteTenant = async () => {
		setDeleteError("");

		if (!password.trim()) {
			setDeleteError("Password is required");
			return;
		}

		if (password.length < 6) {
			setDeleteError("Password must be at least 6 characters");
			return;
		}

		try {
			await tenantService.deleteTenant(password);
			trackEvent("delete_tenant");

			setPassword("");
			setShowModal(false);

			setUser(null);
			localStorage.removeItem("access_token");
			localStorage.removeItem("refresh_token");
			navigate("/auth/signup");
		} catch (error) {
			if (error instanceof WrongPasswordError) {
				setDeleteError("Incorrect password");
			} else {
				setDeleteError("Something went wrong");
			}
		}
	};

	return (
		<>
			<Title> {isOrg ? "Organization Info" : "Class Info"}</Title>
			<FormGroup>
				<Label>{isOrg ? "Organization Name:" : "Class Name:"}</Label>
				<Input
					type="text"
					defaultValue={className}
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
			disabled={className.trim()===user?.tenant?.name || pending}>Save Changes</Button>

				<DeleteText onClick={() => setShowModal(true)}>
					Delete {isOrg ? "organization" : "class"} permanently.
				</DeleteText>

			{showModal && (
				<Modal onDismiss={() => setShowModal(false)} width={500}>
					<ModalTitle>Permanently delete '{className}'?</ModalTitle>

					<ModalText>
						All {isOrg && "classes, "}assignments, quizzes, grade sheets and accounts will be deleted.
						This action cannot be undone.
					</ModalText>

					<PasswordInput
						type="password"
						placeholder="Your password"
						value={password}
						onChange={(e) => setPassword(e.target.value)}
					/>

					<CenteredButton>
						<DeleteButton onClick={handleDeleteTenant}>Delete</DeleteButton>
					</CenteredButton>

					{deleteError && <ModalErrorNotice>{deleteError}</ModalErrorNotice>}
				</Modal>
			)}
		</>
	);
}
