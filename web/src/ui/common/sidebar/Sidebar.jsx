import { faCircleUser, faGear, faArrowLeft } from '@fortawesome/free-solid-svg-icons';
import { Link, NavLink } from "react-router-dom";
import styled from "styled-components";
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';

const SidebarContainer = styled("div")`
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
const SidebarTitle = styled("div")`
	width: 100%;
	height: 80px;
	padding: 0 15px;
	display: flex;
	align-items: center;
`;
const Title = styled("h1")`
	color: var(--color-primary);
	font-size: 30px;
	margin: 0;
	white-space: nowrap;
	overflow: hidden;
	text-overflow: ellipsis;
`;
const BackButton = styled(Link)`
	color: var(--color-primary);
	font-size: 20px;
	margin-right: 15px;
	text-decoration: none;
	display: flex;
	align-items: center;
	&:hover {
		color: #a31d1d;
	}
`;
const SidebarList = styled("div")`
	width: 100%;
	flex: 1;
	background: var(--color-background);
	border-radius: 20px;
	overflow-x: auto;
`;
const ListItem = styled(NavLink)`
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
const ItemIcon = styled(FontAwesomeIcon)`
	font-size: 25px;
`;
const ItemName = styled("p")`  
	align-content: center;
	margin-inline-start: 10px;
	font-weight: 100;
	font-size: 15px;
`;
const SidebarProfile = styled(Link)`
	width: 100%;
	height: 70px;
	padding: 0 20px;
	margin: 10px 0;
	border-radius: 20px;
	display: flex;
	align-items: center;
	color: black;
	text-decoration: none;

	&:hover {
		background: #ddd;
		paddi
	}
`;
const SidebarProfileDetails = styled("div")`
	width: 50%;
	height: auto;
	display: flex;  
	flex: 1;
	align-items: center;
`;
const ProfileAvatar = styled(FontAwesomeIcon)`
	width: 35px;
	height: auto;
	margin: 0 15px 0 0;
`;
const ProfileName = styled("p")`
	font-size: 15px;
`;
const SidebarProfileSettings = styled("div")`
`;
const SettingsIcon = styled(FontAwesomeIcon)`
	width: 18px;
	height: auto;
`;

export default function Sidebar({ tenant, type, name, routes, showBackButton, backRoute }) {

	return (
		<>
			<SidebarContainer>
				<SidebarTitle>
					{showBackButton && backRoute && (
						<BackButton to={backRoute}>
							<FontAwesomeIcon icon={faArrowLeft} />
						</BackButton>
					)}
					<Title>{tenant}</Title>
				</SidebarTitle>
				<SidebarList>
					{routes.map(({ route, label, icon }) =>
						<ListItem to={route}>
							<ItemIcon icon={icon} />
							<ItemName>{label}</ItemName>
						</ListItem>
					)}
				</SidebarList>
				<SidebarProfile to={`/${type.toLowerCase()}/profile`}>
					<SidebarProfileDetails>
						<ProfileAvatar icon={faCircleUser} />
						<ProfileName>{name}</ProfileName>
					</SidebarProfileDetails>
					<SidebarProfileSettings>
						<SettingsIcon icon={faGear} />
					</SidebarProfileSettings>
				</SidebarProfile>
			</SidebarContainer>
		</>
	);
}
