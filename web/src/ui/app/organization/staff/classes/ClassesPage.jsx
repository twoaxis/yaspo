import React, { useContext, useEffect, useState } from "react";
import styled from "styled-components";
import UserContext from "../../../../../context/UserContext";
import { Link, Navigate } from "react-router-dom";
import { faPlus, faPen, faTrash } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import CreateClassModal from "./CreateClassModal";
import ClassesService from "../../../../../services/classes.service";

const Container = styled.div`
  padding: 2rem;
  width: 100%;
`;

const Header = styled.div`
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 2rem;
`;

const TenantName = styled.h1`
  font-size: 24px;
  font-family: "Sen", sans-serif;
  margin: 0;
`;

const UserCircle = styled.div`
  width: 40px;
  height: 40px;
  border-radius: 50%;
  background-color: #a72222;
  color: white;
  display: flex;
  justify-content: center;
  align-items: center;
  font-weight: bold;
  font-size: 18px;
`;

const Grid = styled.div`
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
  gap: 20px;
`;

const ClassCard = styled(Link)`
  display: block;
  background: white;
  border-radius: 8px;
  padding: 20px;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
  text-decoration: none;
  color: inherit;
  transition: transform 0.2s;
  position: relative;

  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
  }
`;

const ClassName = styled.h2`
  margin: 0 0 10px 0;
  font-size: 18px;
  color: #333;
`;

const CreateCard = styled.div`
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: center;
  background: #f8f9fa;
  border: 2px dashed #dee2e6;
  border-radius: 8px;
  padding: 20px;
  cursor: pointer;
  min-height: 100px;
  transition: all 0.2s;

  &:hover {
    background: #e9ecef;
    border-color: #ced4da;
  }
`;

const ActionButtons = styled.div`
  position: absolute;
  top: 10px;
  right: 10px;
  display: flex;
  gap: 8px;
`;

const ActionIcon = styled(FontAwesomeIcon)`
  color: #6c757d;
  cursor: pointer;
  padding: 4px;

  &:hover {
    color: #343a40;
  }
`;

export default function ClassesPage() {
  const { user } = useContext(UserContext);
  const [classes, setClasses] = useState([]);
  const [isCreateModalOpen, setIsCreateModalOpen] = useState(false);

  const hasManageClasses = user?.permissions?.includes("MANAGE_CLASSES");

  useEffect(() => {
    fetchClasses();
  }, []);

  const fetchClasses = async () => {
    try {
      const service = new ClassesService();
      const response = await service.getClasses();
      setClasses(response.data);
    } catch (error) {
      console.error("Failed to fetch classes", error);
    }
  };

  const handleEdit = (e, classId) => {
    e.preventDefault(); // Prevent navigating to the class
    console.log("Edit class", classId);
  };

  const handleDelete = (e, classId) => {
    e.preventDefault(); // Prevent navigating to the class
    console.log("Delete class", classId);
  };

  if (!user || user.type !== "STAFF") return <Navigate to="/auth/login" />;

  return (
    <Container>
      <Header>
        <TenantName>{user?.tenant?.name || "Organization"}</TenantName>
        <UserCircle>
          {user?.name?.charAt(0)?.toUpperCase() || "U"}
        </UserCircle>
      </Header>

      <Grid>
        {classes.map((cls) => (
          <ClassCard key={cls.id} to={`/org/classes/${cls.id}`}>
            <ClassName>{cls.name}</ClassName>
            {hasManageClasses && (
              <ActionButtons>
                <ActionIcon
                  icon={faPen}
                  onClick={(e) => handleEdit(e, cls.id)}
                />
                <ActionIcon
                  icon={faTrash}
                  onClick={(e) => handleDelete(e, cls.id)}
                />
              </ActionButtons>
            )}
          </ClassCard>
        ))}

        {hasManageClasses && (
          <CreateCard onClick={() => setIsCreateModalOpen(true)}>
            <FontAwesomeIcon icon={faPlus} size="2x" color="#6c757d" />
            <div style={{ marginTop: "10px", color: "#6c757d" }}>
              Create new class
            </div>
          </CreateCard>
        )}
      </Grid>

      {isCreateModalOpen && (
        <CreateClassModal
          onClose={() => setIsCreateModalOpen(false)}
          onSuccess={() => {
            setIsCreateModalOpen(false);
            fetchClasses();
          }}
        />
      )}
    </Container>
  );
}
