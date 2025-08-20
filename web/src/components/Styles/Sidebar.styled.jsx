import { NavLink } from "react-router-dom";
import styled, { createGlobalStyle } from "styled-components";
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';

export const GlobalStyle = createGlobalStyle`
    *{
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }
`
export const SidebarContainer = styled("div")`
    width: 18%;
    height: 100vh;
    background: #F0F0F0;
    position: fixed;
    left: 0;
    top: 0;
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
    border-radius: 32px;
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
    height: 10%;
    position: relative;
    align-items: center;
    text-decoration: none;
    transition: all 0.3s ease;
    padding: 0 28px;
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
    width: 22px;
    height: 22px;
    align-content: center;
`;
export const ItemName = styled("h5")`  
    align-content: center;
    margin: 0 10px;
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
    width: 48%;
    height: auto;
    display: flex;  
    align-items: center;
    justify-content: space-between;
`;
export const ProfileAvatar = styled(FontAwesomeIcon)`
    width: 35px;
    height: auto;
`;
export const ProfileName = styled("p")`
    font-size: 12px;
`;
export const SidebarProfileSettings = styled("div")`
    width: 10%;
`;
export const SettingsIcon = styled(FontAwesomeIcon)`
    width: 20px;
    height: auto;
`;