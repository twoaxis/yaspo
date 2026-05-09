import { useContext, useState } from "react";
import styled from "styled-components";
import UserContext from "../../../../context/UserContext";
import AuthService from "../../../../services/auth.service";
import UserService from "../../../../services/user.service";
import { trackEvent } from "../../../../lib/analytics";
import usePermission from "../../../../hooks/usePermission";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faUser, faSignOutAlt, faPen, faCheck, faTimes } from "@fortawesome/free-solid-svg-icons";

const Page = styled.section`
	width: 100%;
	padding: 60px;
	box-sizing: border-box;
	background-color: #fff;
	min-height: 100vh;
`;

const HeaderSection = styled.div`
	display: flex;
	align-items: center;
	gap: 30px;
	margin-bottom: 50px;
`;

const AvatarContainer = styled.div`
	width: 120px;
	height: 120px;
	background-color: #f49a9a;
	border-radius: 50%;
	display: flex;
	align-items: center;
	justify-content: center;
	flex-shrink: 0;
	svg {
		font-size: 4rem;
		color: #a72222;
		margin-top: 15px;
	}
`;

const UserInfo = styled.div`
	display: flex;
	flex-direction: column;
	justify-content: center;
`;

const Name = styled.h1`
	font-size: 32px;
	font-weight: 600;
	margin: 0;
	color: #222;
`;

const NameInput = styled.input`
	font-size: 32px;
	font-weight: 600;
	margin: 0;
	color: #222;
	border: 1px solid #ccc;
	border-radius: 4px;
	padding: 0 4px;
	max-width: 300px;
`;

const EditButton = styled.button`
	background: none;
	border: none;
	cursor: pointer;
	color: #666;
	margin-left: 10px;
	font-size: 20px;
	&:hover {
		color: #333;
	}
`;

const NameContainer = styled.div`
	display: flex;
	align-items: center;
`;

const Role = styled.p`
	font-size: 18px;
	color: #a31d1d;
	font-weight: 500;
	margin: 4px 0 8px 0;
`;

const Email = styled.p`
	font-size: 16px;
	color: #666;
	margin: 0;
`;

const ContentSection = styled.div`
	max-width: 400px;
	border-top: 1px solid #eee;
	padding-top: 40px;
`;

const LogoutButton = styled.button`
	color: white;
	background-color: #a31d1d;
	padding: 12px 24px;
	border-radius: 8px;
	font-size: 16px;
	font-weight: 600;
	cursor: pointer;
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 10px;
	transition: all 0.2s;
	border: none;
`;

export default function ProfilePage() {
	const { user, setUser } = useContext(UserContext);
	const authService = new AuthService();
	const userService = new UserService();
	const { hasPermission } = usePermission();

	const [isEditing, setIsEditing] = useState(false);
	const [newName, setNewName] = useState(user?.name || "");

	const handleLogout = async () => {
		trackEvent("user_logout");
		await authService.logout();
	};

	const handleSave = async () => {
		try {
			await userService.updateSelfProfile(newName);
			setUser({ ...user, name: newName });
			trackEvent("update_profile", { new_name: newName });
			setIsEditing(false);
		} catch (err) {
			console.error("Failed to update profile", err);
		}
	};

	if (!user) return null;

	const roleDisplay = user.type === "STAFF" ? "Staff Member" : "Student";

	return (
		<Page>
			<HeaderSection>
				<AvatarContainer>
					<FontAwesomeIcon icon={faUser} />
				</AvatarContainer>
				<UserInfo>
					<NameContainer>
						{isEditing ? (
							<>
								<NameInput
									value={newName}
									onChange={(e) => setNewName(e.target.value)}
								/>
								<EditButton aria-label="Save name" onClick={handleSave}>
									<FontAwesomeIcon icon={faCheck} />
								</EditButton>
								<EditButton aria-label="Cancel editing" onClick={() => {
									setIsEditing(false);
									setNewName(user.name);
								}}>
									<FontAwesomeIcon icon={faTimes} />
								</EditButton>
							</>
						) : (
							<>
								<Name>{user.name}</Name>
								{hasPermission("MANAGE_SELF_PROFILE") && (
									<EditButton aria-label="Edit name" onClick={() => {
										setNewName(user.name);
										setIsEditing(true);
									}}>
										<FontAwesomeIcon icon={faPen} />
									</EditButton>
								)}
							</>
						)}
					</NameContainer>
					<Role>{roleDisplay}</Role>
					<Email>{user.email}</Email>
				</UserInfo>
			</HeaderSection>

			<ContentSection>
				<LogoutButton onClick={handleLogout}>
					<FontAwesomeIcon icon={faSignOutAlt} />
					Logout from Account
				</LogoutButton>
			</ContentSection>
		</Page>
	);
}
