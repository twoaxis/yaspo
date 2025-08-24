import React, { useState } from 'react'
import { faBars, faCircleUser, faFile, faGear, faMessage, faPeopleGroup, faSquareCheck } from '@fortawesome/free-solid-svg-icons';
import { NavLink } from "react-router-dom";
import styled from "styled-components";
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';

export const SidebarContainer = styled("div")`
    width: 300px;
    height: 100vh;
    background: var(--color-background-secondary);
    position: fixed;
    left: 0;
    top: 0;
    padding: 2px 17px;
    overflow-y: scroll;
    &::-webkit-scrollbar{
        display: none;
    }
    `;
export const SidebarTitle = styled("div")`
    width: 100%;
    height: 60px;
    padding: 0 15px;
    align-content: center;
    `;
export const Title = styled("h1")`
    color: var(--color-primary);
    font-size: 30px;
    `;
export const SidebarList = styled("div")`
    width: 100%;
    height: calc(100% - 120px);
    background: var(--color-background);
    border-radius: 20px;
    overflow: hidden;
    `;
export const SidebarListItems = styled("ul")`
    width: 100%;
    height: 100%;
    position: relative;
    z-index: 2;
    overflow-y: scroll;
    &::-webkit-scrollbar{
        display: none;
    }
    `;
export const ListItem = styled(NavLink)`
    width: 100%;
    height: 45px;
    position: relative;
    align-items: center;
    text-decoration: none;
    transition: all 0.3s ease;
    padding: 0 25px;
    display: flex;
    color: #000;
    cursor: default;
    &::before{
        content: '';
        position: absolute;
        left: 0;
        top: 0;
        width: 0;
        height: 100%;
        background: var(--color-primary);
        z-index: -1;
        transition: all 0.5s ease;
    }
    &.active{
        color: var(--color-background);
    }
    &.active::before{
        width: 100%;
    }
`;
export const ItemIcon = styled(FontAwesomeIcon)`
    width: 18px;
    height: auto;
    align-content: center;
    `;
export const ItemName = styled("p")`  
    align-content: center;
    margin: 2px 12px 0;
    font-weight: 100;
    font-size: 13px;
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
    const [list, setList] = useState([
        {
            icon: faMessage, name: "Announcements", to: ""
        },
        {
            icon: faBars, name: "Quizzes", to: "Quizzes"
        },
        {
            icon: faFile, name: "Grade Sheets", to: "GradeSheets"
        },
        {
            icon: faSquareCheck , name: "Assignments", to: "Assignments"
        },
        {
            icon: faPeopleGroup, name: "Students", to: "Students"
        },
        {
            icon: faGear , name: "Settings", to: "Settings"
        },
    ])
    return (
        <>
            <SidebarContainer>
                <SidebarTitle>
                    <Title>Math 2025</Title>
                </SidebarTitle>
                <SidebarList>
                    <SidebarListItems>
                            {list.map((items) =>
                                <ListItem to={items.to}>
                                    <ItemIcon icon={items.icon} />
                                    <ItemName>
                                        {items.name}
                                    </ItemName>
                                </ListItem>
                            )}
                    </SidebarListItems>
                </SidebarList>
                <SidebarProfile>
                    <SidebarProfileDetails>
                        <ProfileAvatar icon={faCircleUser}/>
                        <ProfileName>
                            John Smith
                        </ProfileName>
                    </SidebarProfileDetails>
                    <SidebarProfileSettings>
                        <SettingsIcon  icon={faGear} />
                    </SidebarProfileSettings>
                </SidebarProfile>
            </SidebarContainer>
        </>
    )
}
