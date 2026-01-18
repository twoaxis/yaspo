import { React, useState, useEffect, useContext } from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faAdd,
	faCircleUser,
	faEllipsisV,
} from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";
import StudentService from "../../../../../services/student.service";
import StudentContext from "../../../../../context/StudentContext";
import StudentModal from "./StudentModal";
import ErrorNotice from "../../../../common/notice/Error";
import { faSpinner } from "@fortawesome/free-solid-svg-icons";


export const AddContainer = styled.div`
	width: 100%;
	height: 100%;
	padding: 30px;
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
	position: relative;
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
export const Loading = styled(FontAwesomeIcon)`
	position: absolute;
	left: 0;
	right: 0;
	top: 0;
	bottom: 0;
	margin: auto;
	font-size: 40px;
`;
export const Name = styled.p`
	font-size: 18px;
	font-weight: 100;
	margin: 0 20px;
`;

export const Toggle = styled.button`
	position: absolute;
	border: solid 1px var(--color-border);
	right: 40px;
	bottom: 8px;
	height: 30px;
	width: 100px;
	box-shadow: 0 0 10px #0003;
	background: white;
	display: flex;
	justify-content: center;
	align-items: center;
	border-radius: 5px;
	color: black;
	cursor: pointer;
	&:hover {
		background: #eee;
	}
`;


export default function StudentsPage() {
	const studentservice = new StudentService();

	const { students, setStudents } = useContext(StudentContext);
	const [openedOptions, setOpenedOptions] = useState(null);
	const [showModal, setShowModal] = useState(false);
	const [Error, setError] = useState(false);
	const [pending, setPending] = useState(true);


	const handleDeleteStudent = async (student) => {
		try {
			await studentservice.deleteStudent(student.id);
			setStudents((prev) => prev.filter((s) => s.id !== student.id));
		} catch (err) {
			console.error(err);
		}
	};
	const handleToggleOptions = (index) => {
		if (openedOptions === index) {
			setOpenedOptions(null);
		} else {
			setOpenedOptions(index);
		}
	};

	useEffect(() => {

		(async () => {
			try {
				setStudents( await studentservice.getStudents());
			} catch {
				setError(true);
			}finally {
				setPending(false);
			} 
		})();
	}, []);
	return (
    <>
      {showModal && <StudentModal onDismiss={() => setShowModal(false)} />}

      <AddContainer onClick={() => setOpenedOptions(null)}>
        <BtnAdd>
          <BtnDiv onClick={() => setShowModal(true)}>
            <FontAwesomeIcon icon={faAdd} size="2xl" />
          </BtnDiv>
        </BtnAdd>
        <AddContainer>
          {pending && <Loading icon={faSpinner} spin={true} />}
          {students.map((student, index) => (
            <List key={index}>
              {Error && <ErrorNotice>Failed to load students</ErrorNotice>}

              <Profilediv>
                <Icon icon={faCircleUser}></Icon>
                <Name>{student.name}</Name>
              </Profilediv>
              <BtnDiv>
                <FontAwesomeIcon
                  icon={faEllipsisV}
                  size="xl"
                  onClick={(e) => {
                    handleToggleOptions(index);
                    e.stopPropagation();
                  }}
                />
                {openedOptions === index ? (
                  <Toggle
                    onClick={() => {
                      handleDeleteStudent(student);
                    }}
                  >
                    Delete
                  </Toggle>
                ) : (
                  ""
                )}
              </BtnDiv>
            </List>
          ))}
        </AddContainer>
      </AddContainer>
    </>
  );
}
