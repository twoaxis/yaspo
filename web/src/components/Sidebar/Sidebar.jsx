import React, { useState } from 'react'
import { SidebarContainer, SidebarList, SidebarProfile, ProfileAvatar, SidebarProfileDetails, SidebarTitle, Title, GlobalStyle, ProfileName, SidebarProfileSettings, SettingsIcon, ListItem, SidebarListItems, ItemIcon, ItemName } from '../Styles/Sidebar.styled'
import { faBars, faCircleUser, faFile, faGear, faMessage, faPeopleGroup, faSquareCheck } from '@fortawesome/free-solid-svg-icons';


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
            <GlobalStyle/>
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
