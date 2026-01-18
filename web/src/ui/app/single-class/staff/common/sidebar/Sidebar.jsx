import React, { useContext, useState } from 'react'
import { faBars, faCircleUser, faFile, faGear, faMessage, faPeopleGroup, faSquareCheck } from '@fortawesome/free-solid-svg-icons';
import { NavLink } from "react-router-dom";
import styled from "styled-components";
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import UserContext from "../../../../../../context/UserContext";

export const SidebarContainer = styled("div")`
	width: 350px;
	height: 100vh;
	background: var(--color-background-secondary);
	position: fixed;
	left: 0;
	top: 0;
	padding: 2px 17px;
	overflow-y: scroll;
	display: flex;
	flex-direction: column;
	&::-webkit-scrollbar{
		display: none;
	}
`;
export const SidebarTitle = styled("div")`
	width: 100%;
	height: 80px;
	padding: 0 15px;
	align-content: center;
`;
export const Title = styled("h1")`
	color: var(--color-primary);
	font-size: 30px;
`;
export const SidebarList = styled("div")`
	width: 100%;
	flex: 1;
	background: var(--color-background);
	border-radius: 20px;
	overflow-x: auto;
`;
export const ListItem = styled(NavLink)`
	width: 100%;
	height: 60px;
	text-decoration: none;
	padding: 0 25px;
	display: flex;
	align-items: center;
	color: #000;
	cursor: pointer;

	&.active{
		color: var(--color-background);
		background: var(--color-primary);
	}
`;
export const ItemIcon = styled(FontAwesomeIcon)`
	font-size: 25px;
`;
export const ItemName = styled("p")`  
	align-content: center;
	margin-inline-start: 10px;
	font-weight: 100;
	font-size: 15px;
`;
export const SidebarProfile = styled("div")`
	width: 100%;
	height: 60px;
	padding: 0 10px 0 5px;
	display: flex;
	align-items: center;
	`;
export const SidebarProfileDetails = styled("div")`
	width: 50%;
	height: auto;
	display: flex;  
	flex: 1;
	align-items: center;
	`;
export const ProfileAvatar = styled(FontAwesomeIcon)`
	width: 35px;
	height: auto;
	margin: 0 30px 0 0;
	`;
export const ProfileName = styled("p")`
	font-size: 12px;
	`;
export const SidebarProfileSettings = styled("div")`
	width: 10%;
	`;
export const SettingsIcon = styled(FontAwesomeIcon)`
	width: 18px;
	height: auto;
	`;

export default function Sidebar() {
	const {user, setUser}=useContext(UserContext);
	return (
    <>
      <SidebarContainer>
        <SidebarTitle>
          <Title>{user?.tenant?.name}</Title>
        </SidebarTitle>
        <SidebarList>
          <ListItem to="/staff/announcements">
            <ItemIcon icon={faMessage} />
            <ItemName>Announcements</ItemName>
          </ListItem>
          <ListItem to="/staff/quizzes">
            <ItemIcon icon={faBars} />
            <ItemName>Quizzes</ItemName>
          </ListItem>
          <ListItem to="/staff/gradesheets">
            <ItemIcon icon={faFile} />
            <ItemName>Grade Sheet</ItemName>
          </ListItem>
          <ListItem to="/staff/assignments">
            <ItemIcon icon={faSquareCheck} />
            <ItemName>Assignments</ItemName>
          </ListItem>
          <ListItem to="/staff/students">
            <ItemIcon icon={faPeopleGroup} />
            <ItemName>Students</ItemName>
          </ListItem>
          <ListItem to="/staff/settings">
            <ItemIcon icon={faGear} />
            <ItemName>Settings</ItemName>
          </ListItem>
        </SidebarList>
        <SidebarProfile>
          <SidebarProfileDetails>
            <ProfileAvatar icon={faCircleUser} />
            <ProfileName>{user?.name}</ProfileName>
          </SidebarProfileDetails>
          <SidebarProfileSettings>
            <SettingsIcon icon={faGear} />
          </SidebarProfileSettings>
        </SidebarProfile>
      </SidebarContainer>
    </>
  );
}
