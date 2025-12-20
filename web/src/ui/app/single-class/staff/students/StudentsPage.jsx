import{ useState }from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faAdd,
	faCircleUser,
	faEllipsisV,
} from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import Modal from "../../../../common/prompts/Modal";
import InputField from "../../../../common/input/InputField";

export const AddContainer = styled.div`
	width: 700px;
	margin: 50px auto;
`;

export const BtnAdd = styled.div`
	width: 630px;
	margin: auto;
	padding: 0 30px;
	display: flex;
	align-items: center;
	justify-content: flex-end;
`;

export const BtnDiv = styled.button`
	width: 48px;
	height: 48px;
	display: flex;
	background-color: transparent;
	border: transparent;
	justify-content: center;
	align-items: center;
`;

export const List = styled.div`
	width: 600px;
	height: 48px;
	margin: 10px auto;
	overflow-y: auto;
	display: flex;
	align-items: center;
	justify-content: space-between;
`;
export const Profilediv = styled.div`
	width: calc(100%-48px);
	height: 48px;
	display: flex;
	align-items: center;
`;
export const Icon = styled(FontAwesomeIcon)`
	width: 30px;
	height: auto;
	margin-left: 12px;
`;
export const Name = styled.p`
	font-size: 18px;
	font-weight: 100;
	margin: 0 20px;
`;

export const Form = styled.form`
	z-index: 2;
	background-color: white;
	border-radius: 15px;
`;
export const Text = styled.p`
	font-size: 24px;
`;
export const CheckBox = styled.input`
	accent-color: #a72222;
	width: 15px;
	height: 15px;
	margin-right: 10px;
`;
export const CheckDiv = styled.div`
	display: flex;
	align-items: center;
	padding-top: 20px;
`;
export const Disabled = styled.div`
	opacity: 0.2;
`;
export const LoginButton = styled(Button)`
	margin-top: 20px;
`;
export const LoginDiv = styled.div`
	display: flex;
	justify-content: center;
`;


export default function StudentsPage() {
	const [ showModal, setShowModal ] = useState(false);
	return (
		<>
			{showModal && <Modal onDismiss={() => setShowModal(false)}>
				<Form>
					<Text>Add Student</Text>
					<InputField
						id="name"
						label="Name"
						name="name"
						type="text"
						placeholder="Enter your name"
					/>
					<InputField
						id="email"
						label="Email"
						name="email"
						type="email"
						placeholder="Enter your email"
					/>
					<CheckDiv>
						<CheckBox
							id="autoGenerate"
							type="checkbox"
							onClick={() => {
								// setischecked(!ischecked);
							}}
						></CheckBox>
						<label htmlFor="autoGenerate">Auto generate password</label>
					</CheckDiv>
					{true ? (
						<>
							<InputField
								id="password"
								label="Password"
								name="password"
								type="password"
								placeholder="•••••••••••••••••"
							/>
							<CheckDiv>
								<CheckBox
									id="send-instruct"
									type="checkbox"
									checked
								></CheckBox>
								<label htmlFor="send-instruct">
									Send user instructions on how to login
								</label>
							</CheckDiv>
							<LoginDiv>
								<LoginButton>Create Student</LoginButton>
							</LoginDiv>
						</>
					) : (
						<>
							<Disabled>
								<CheckDiv>
									<CheckBox
										id="send-instruct"
										type="checkbox"
										checked
										readOnly
									></CheckBox>
									<label htmlFor="send-instruct">
										Send user instructions via email on how to login
									</label>
								</CheckDiv>
							</Disabled>
							<LoginDiv>
								<LoginButton>Create Student</LoginButton>
							</LoginDiv>
						</>
					)}
				</Form>

			</Modal>}
			<AddContainer>
				<BtnAdd>
					<BtnDiv onClick={()=>setShowModal(true)}>
						<FontAwesomeIcon icon={faAdd} size="2xl" />
					</BtnDiv>
				</BtnAdd>
				<List>
					<Profilediv>
						<Icon icon={faCircleUser}></Icon>
						<Name>Rodina Hazem </Name>
					</Profilediv>
					<BtnDiv>
						<FontAwesomeIcon icon={faEllipsisV} size="xl" />
					</BtnDiv>
				</List>
			</AddContainer>
		</>
	);
}
