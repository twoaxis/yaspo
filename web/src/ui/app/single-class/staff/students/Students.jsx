import React from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
  faAdd,
  faCircleUser,
  faEllipsisV,
} from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";

export const StudentPage = styled("div")`
  width: calc(100% - 300px);
  height: 100vh;
  position: fixed;
  right: 0;
  top: 0;
  overflow-y: scroll;
`;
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
export const StudentList = styled.div`
  width: 630px;
  height: 550px;
  margin: 20px auto;
  overflow-y: auto;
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
export default function Students(props) {
  return (
    <>
      <StudentPage>
        <AddContainer>
          <BtnAdd>
            <BtnDiv onClick={props.event}>
              <FontAwesomeIcon icon={faAdd} size="2xl" />
            </BtnDiv>
          </BtnAdd>
          <StudentList>
            <List>
              <Profilediv>
                <Icon icon={faCircleUser}></Icon>
                <Name>Rodina Hazem </Name>
              </Profilediv>
              <BtnDiv>
                <FontAwesomeIcon icon={faEllipsisV} size="xl" />
              </BtnDiv>
            </List>
          </StudentList>
        </AddContainer>
      </StudentPage>
    </>
  );
}
