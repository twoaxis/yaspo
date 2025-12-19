import { useState, useContext } from "react";
import { useNavigate } from "react-router-dom";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import TenantService from "../../../../../services/tenant.service";
import UserContext from "../../../../../context/UserContext";
import ErrorNotice from "../../../../common/notice/Error";
import SuccessNotice from "../../../../common/notice/Success";
import { WrongPasswordError } from "../../../../../errors/tenant.errors";
import Modal from "../../../../common/prompts/Modal";

const PageContainer = styled.div`
  margin-left: 20px;
  padding: 40px;
  font-family: "Sen", sans-serif;
`;

const Title = styled("p")`
  font-size: 30px;
  margin-bottom: 20px;
`;

const Tabs = styled.div`
  width: 300px;
  display: flex;
  border-bottom: 1px solid #ccc;
  margin-bottom: 20px;
`;

const Tab = styled.div`
  padding: 10px 35px;
  cursor: pointer;
  font-size: 14px;
  border-bottom: 2px solid
    ${(props) => (props.active ? "var(--color-primary)" : "none")};
  margin-bottom: -1px;
  color: ${(props) => (props.active ? "var(--color-primary)" : "#333")};
  transition: color 0.3s;
`;

const FormGroup = styled.div`
  margin-bottom: 20px;
`;

const Label = styled.span`
  display: block;
  margin-bottom: 15px;
`;

const Input = styled.input`
  width: 300px;
  height: 35px;
  padding: 10px;
  font-size: 14px;
  border: 1px solid black;
  border-radius: 5px;
`;

const DeleteText = styled.p`
  margin-top: 60px;
  color: red;
  cursor: pointer;
  font-size: 14px;
  &:hover {
    text-decoration: underline;
  }
`;

const PasswordInput = styled.input`
  width: 100%;
  padding: 10px;
  margin-bottom: 20px;
  border: 1px solid #ccc;
  border-radius: 6px;
  font-size: 14px;
`;

const InputErrorNotice = styled(ErrorNotice)`
  width: 300px;
  margin-top: 5px;
`;

const ModalErrorNotice = styled(ErrorNotice)`
  width: 100%;
  margin-top: 10px;
`;

const ModalTitle = styled.h3`
  font-size: 18px;
  margin-bottom: 15px;
`;
const ModalText = styled.p`
  font-size: 13px;
  margin-bottom: 20px;
`;
const CenteredButton = styled.div`
  display: flex;
  justify-content: center;
  margin-top: 10px;
`;

export default function Settings() {
  const [activeTab, setActiveTab] = useState("Info");
  const { user, setUser } = useContext(UserContext);
  const [className, setClassName] = useState(user?.tenant?.name || "");
  const [showModal, setShowModal] = useState(false);
  const [password, setPassword] = useState("");
  const [infoError, setInfoError] = useState("");
  const [infoSuccess, setInfoSuccess] = useState("");
  const [deleteError, setDeleteError] = useState("");
  const tenantService = new TenantService();

  const navigate = useNavigate();

  const handleSaveChanges = async () => {
    setInfoError("");
    setInfoSuccess("");

    if (!className.trim()) {
      setInfoError("Class name is required.");
      return;
    }

    try {
      await tenantService.updateClassName(className);
      setInfoSuccess("Class name updated successfully");
    } catch (error) {
      setInfoError(error.message || "Something went wrong.");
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
    <PageContainer>
      <Title>Class Settings</Title>

      <Tabs>
        <Tab active={activeTab === "Info"} onClick={() => setActiveTab("Info")}>
          Info
        </Tab>
        <Tab
          active={activeTab === "Staff"}
          onClick={() => setActiveTab("Staff")}
        >
          Staff
        </Tab>
        <Tab
          active={activeTab === "Billing"}
          onClick={() => setActiveTab("Billing")}
        >
          Billing
        </Tab>
      </Tabs>

      {activeTab === "Info" && (
        <>
          <FormGroup>
            <Label>Class Name:</Label>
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

          <Button onClick={handleSaveChanges}>Save Changes</Button>

          <DeleteText onClick={() => setShowModal(true)}>
            Delete class permanently.
          </DeleteText>
        </>
      )}

      {activeTab === "Staff" && <p>Staff settings content...</p>}
      {activeTab === "Billing" && <p>Billing settings content...</p>}

      {showModal && (
        <Modal onDismiss={() => setShowModal(false)} width={400}>
          <ModalTitle>Permanently delete '{className}'?</ModalTitle>

          <ModalText>
            All assignments, quizzes, grade sheets and accounts will be deleted.
            This action cannot be undone.
          </ModalText>

          <PasswordInput
            type="password"
            placeholder="Your password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
          />

          <CenteredButton>
            <Button onClick={handleDeleteTenant}>Confirm Deletion</Button>
          </CenteredButton>

          {deleteError && <ModalErrorNotice>{deleteError}</ModalErrorNotice>}
        </Modal>
      )}
    </PageContainer>
  );
}
