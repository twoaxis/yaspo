import React from 'react'
import Sidebar from '../sidebar/Sidebar';
import { Outlet } from 'react-router-dom';
// import styled from 'styled-components';


//  this style must be in every page 
// export const AdminPages = styled("div")`
//     width: calc(100% - 300px);
//     height: 100vh;
//     position: fixed;
//     right: 0;
//     top: 0;
//     overflow-y: scroll;
// `
export default function Layout() {
    return (
        <>
            <Sidebar />
            {/* <AdminPages> */}
            <Outlet></Outlet>
            {/* </AdminPages> */}
        </>
    )
}
