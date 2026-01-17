import { React, useState, useContext } from "react";
import Modal from "../../../../common/prompts/Modal";
import InputField from "../../../../common/input/InputField";
import Error from "../../../../common/notice/Error";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import StudentContext from "../../../../../context/StudentContext";
import StudentService from "../../../../../services/student.service";
import { EmailAlreadyExistsError , UserDoesNotExistError } from "../../../../../errors/student.errors";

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
export const CreationButton = styled(Button)`
	margin-top: 20px;
`;
export const CreationDiv = styled.div`
	display: flex;
	justify-content: center;
`;
export default function StudentModal({ onDismiss }) {
	const studentservice = new StudentService();
	const { setpupil } = useContext(StudentContext);
	const [serverError, setServerError] = useState("");
	const [sendInstruct, setSendInstruct] = useState(true);
	const [student, setStudent] = useState({
		name: "",
		email: "",
		password: "",
		autogeneratePassword: false,
	});

	const [autoGeneratePassword, setAutoGeneratePassword] = useState(false);
	const [error, setError] = useState({
		name: "",
		email: "",
		password: "",
	});

	function Validated() {
		const newErrors = {
			name: "",
			email: "",
			password: "",
		};

		if (!student.name) {
			newErrors.name = "Name is required";
		} else if (student.name.length < 3) {
			newErrors.name = "Name must be at least 3 characters long";
		}

		if (!student.email) {
			newErrors.email = "Email is required";
		}

		if (!student.password && !autoGeneratePassword) {
			newErrors.password = "Password is required";
		} else if (
			student.password &&
			student.password.length < 6 &&
			!autoGeneratePassword
		) {
			newErrors.password = "Password must be at least 6 characters long";
		}

		setError(newErrors);

		return !newErrors.name && !newErrors.email && !newErrors.password;
	}

	const handleSubmit = async (e) => {
		e.preventDefault();

		if (!Validated()) {
			return;
		}
		const AutoPass = {
			name: student.name,
			email: student.email,
			autoGeneratePassword,
		};

		if (!autoGeneratePassword) {
			AutoPass.password = student.password;
		}

		try {
			await studentservice.addStudent(AutoPass);
			setpupil((prev) => [...prev, AutoPass]);
			onDismiss();
		} catch (err) {
			if (err instanceof EmailAlreadyExistsError) {
				setServerError("This email is already registered.");
			} else {
				setServerError("Something went wrong. Please try again.");
			}
		};
	}
		return (
      <>
        <Modal onDismiss={onDismiss}>
          <Form onSubmit={handleSubmit}>
            <Text>Add Student</Text>
            <InputField
              id="name"
              label="Name"
              name="name"
              type="text"
              placeholder="Enter your name"
              onChange={(e) => {
                setStudent({ ...student, name: e.target.value });
              }}
            />
            {error.name && <Error>{error.name}</Error>}

            <InputField
              id="email"
              label="Email"
              name="email"
              type="email"
              placeholder="Enter your email"
              onChange={(e) => {
                setStudent({ ...student, email: e.target.value });
              }}
            />
            {error.email && <Error>{error.email}</Error>}
            {serverError && <Error>{serverError}</Error>}
            <CheckDiv>
              <CheckBox
                id="autoGenerate"
                type="checkbox"
                checked={autoGeneratePassword}
                onChange={(e) => {
                  const checked = e.target.checked;
                  setAutoGeneratePassword(checked);
                  if (checked) {
                    setStudent((prev) => ({
                      ...prev,
                      password: "",
                    }));
                  }
                }}
              ></CheckBox>
              <label htmlFor="autoGenerate">Auto generate password</label>
            </CheckDiv>
            {!autoGeneratePassword ? (
              <>
                <InputField
                  id="password"
                  label="Password"
                  name="password"
                  type="password"
                  placeholder="•••••••••••••••••"
                  onChange={(e) => {
                    setStudent({ ...student, password: e.target.value });
                  }}
                />
                {error.password && <Error>{error.password}</Error>}

                <CheckDiv>
                  <CheckBox
                    id="send-instruct"
                    type="checkbox"
                    checked={sendInstruct}
                    onChange={(e) => setSendInstruct(e.target.checked)}
                  ></CheckBox>
                  <label htmlFor="send-instruct">
                    Send user instructions on how to login
                  </label>
                </CheckDiv>
              </>
            ) : (
              <>
                <Disabled>
                  <CheckDiv>
                    <CheckBox
                      id="send-instruct"
                      type="checkbox"
                      readOnly
                      checked
                    ></CheckBox>
                    <label htmlFor="send-instruct">
                      Send user instructions via email on how to login
                    </label>
                  </CheckDiv>
                </Disabled>
              </>
            )}
            <CreationDiv>
              <CreationButton>Create Student</CreationButton>
            </CreationDiv>
          </Form>
        </Modal>
      </>
    );
	};
