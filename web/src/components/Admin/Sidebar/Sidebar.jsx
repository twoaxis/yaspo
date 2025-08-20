import React, { useState } from 'react'
import { faBars, faCircleUser, faFile, faGear, faMessage, faPeopleGroup, faSquareCheck } from '@fortawesome/free-solid-svg-icons';
import { NavLink } from "react-router-dom";
import styled from "styled-components";
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';


// ======================================//
//  ==============Style==================//
// ======================================//
export const SidebarContainer = styled("div")`
    width: 260px;
    height: 100vh;
    background: #F0F0F0;
    position: fixed;
    left: 0;
    top: 0;
    display: inline;
    display: flex;
    justify-content: space-evenly;
    flex-flow: column wrap;
    padding: 2px 17px;
    `;
// --------------------//
// Sidebar Title
// --------------------//
export const SidebarTitle = styled("div")`
    width: 100%;
    height: 5%;
    padding: 0 15px;
    `;
export const Title = styled("h1")`
    color: #A72222;
    font-size: 30px;
    `;
// --------------------//
// Sidebar List
// --------------------//
export const SidebarList = styled("div")`
    width: 100%;
    height: 80%;
    background: #FFFFFF;
    border-radius: 20px;
    overflow: hidden;
    `;
export const SidebarListItems = styled("ul")`
    width: 100%;
    height: 100%;
    display: flex;
    flex-flow: column wrap;
    position: relative;
    z-index: 2;
    `;
export const ListItem = styled(NavLink)`
    width: 100%;
    height: 8.5%;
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
        background: #A72222;
        z-index: -1;
        transition: all 0.5s ease;
    }
    &.active{
        color: #fff;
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
// --------------------//
// Sidebar Profile
// --------------------//
export const SidebarProfile = styled("div")`
    width: 100%;
    height: 5%;
    padding: 0 10px 0 5px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    `;
export const SidebarProfileDetails = styled("div")`
    width: 50%;
    height: auto;
    display: flex;  
    align-items: center;
    justify-content: space-between;
    `;
export const ProfileAvatar = styled(FontAwesomeIcon)`
    width: 35px;
    height: auto;
    margin: 0 5px 0 0;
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

// ======================================//
// ==============Component===============//
// ======================================//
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
