import React, { useState, useEffect, useContext, useMemo } from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faAdd,
	faSearch,
	faTrashAlt,
	faFileImport
} from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";
import StaffService from "../../../../../../services/staff.service";
import { trackEvent } from "../../../../../../lib/analytics";

import StaffModal from "./StaffModal";
import BulkImportStaffModal from "../../../../../common/bulk-import/BulkImportStaffModal";
import UpdateStaffModal from "./UpdateStaffModal";
import ResetPasswordStaffModal from "./ResetPasswordStaffModal";
import ErrorNotice from "../../../../../common/notice/Error";
import Alert from "../../../../../common/prompts/Alert";
import AssignClassesModal from "../../common/AssignClassesModal";
import { faUser } from "@fortawesome/free-regular-svg-icons";
import UserContext from "../../../../../../context/UserContext";
import usePermission from "../../../../../../hooks/usePermission";
import { Navigate } from "react-router-dom";
import { SkeletonCard, SkeletonTable, SkeletonPage, SkeletonOverlay } from "../../../../../common/skeleton/Skeleton.jsx";

export default function StaffPage() {
	const { hasPermission } = usePermission();
	const { user } = useContext(UserContext);
	const staffService = new StaffService();
	const [staff, setStaff] = useState([]);

	if (user && user.type !== "STAFF") {
		return <Navigate to="/student" replace />;
	}

	const [selectedStaff, setSelectedStaff] = useState(null);
	const [searchTerm, setSearchTerm] = useState("");
	const [showAssignModal, setShowAssignModal] = useState(false);
	const [showModal, setShowModal] = useState(false);
	const [showUpdateModal, setShowUpdateModal] = useState(false);
	const [showResetPasswordModal, setShowResetPasswordModal] = useState(false);
	const [showBulkModal, setShowBulkModal] = useState(false);
	const [error, setError] = useState(false);
	const [pending, setPending] = useState(true);
	const [showAlert, setShowAlert] = useState(false);

	const isSelf = user?.sub === selectedStaff?.id;

	const loadStaff = async (idToSelect = null) => {
		try {
			const data = await staffService.getStaff();
			setStaff(data);
			if (idToSelect) {
				const updated = data.find((s) => s.id === idToSelect);
				if (updated) setSelectedStaff(updated);
			}
		} catch {
			setError(true);
		} finally {
			setPending(false);
		}
	};

	useEffect(() => {
		loadStaff();
	}, []);

	const handleDeleteStaff = async () => {
		if (!selectedStaff) return;

		try {
			await staffService.deleteStaff(selectedStaff.id);
			trackEvent("delete_staff", { staff_id: selectedStaff.id });
			loadStaff();
			setSelectedStaff(null);
			setShowAlert(false);
		} catch (err) {
			console.error("Failed to delete staff:", err);
			setError(true);
		}
	};

	const filteredStaff = useMemo(() => {
		if (!staff) return undefined;
		const lowercasedTerm = searchTerm.toLowerCase();
		return staff.filter((s) => s.name.toLowerCase().includes(lowercasedTerm));
	}, [staff, searchTerm]);

	if (pending)
		return (
			<div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(250px, 1fr))", gap: "15px" }}>
				{Array.from({ length: 4 }).map((_, index) => (
					<SkeletonCard key={index} height="110px" />
				))}
			</div>
		);
	if (error) return <ErrorNotice />;

	return (
		<PageContainer>
			<StaffListSection>
				<Header>
					<TitleContainer>
						<h2>Staff ({staff?.length || 0})</h2>
						{hasPermission("MANAGE_STAFF") && (
							<HeaderActions>
								<AddButton onClick={() => setShowModal(true)} title="Add Staff">
									<FontAwesomeIcon icon={faAdd} />
								</AddButton>
								<AddButton onClick={() => setShowBulkModal(true)} title="Import CSV/Excel">
									<FontAwesomeIcon icon={faFileImport} />
								</AddButton>
							</HeaderActions>
						)}
					</TitleContainer>

					<SearchWrapper>
						<FontAwesomeIcon
							icon={faSearch}
							className="search-icon"
						/>
						<SearchInput
							placeholder="Filter Staff"
							value={searchTerm}
							onChange={(e) => setSearchTerm(e.target.value)}
						/>
					</SearchWrapper>
				</Header>

				<ListBody>
					{filteredStaff?.map((staffMember) => (
						<StaffItem
							key={staffMember.id}
							active={selectedStaff?.id === staffMember.id}
							onClick={() => setSelectedStaff(staffMember)}
						>
							<SmallAvatarContainer>
								<FontAwesomeIcon icon={faUser} />
							</SmallAvatarContainer>

							<span>{staffMember.name}</span>
						</StaffItem>
					))}
				</ListBody>
			</StaffListSection>
			<DetailsSection>
				{!selectedStaff ? (
					<EmptyState>
						<LargeAvatarContainer>
							<FontAwesomeIcon icon={faUser} />
						</LargeAvatarContainer>
						<h3>Select a staff member</h3>
						<p>
							Select a staff member to view their information, edit, or delete them.
						</p>
					</EmptyState>
				) : (
					<ProfileCard>
						<ProfileHeader>
							<LargeAvatarContainer>
								<FontAwesomeIcon icon={faUser} />
							</LargeAvatarContainer>
							<StaffName>{selectedStaff.name}</StaffName>
							<StaffEmail>{selectedStaff.email}</StaffEmail>
							<AddedDate>
								Added{" "}
								{new Date(
									selectedStaff.created_at,
								).toLocaleDateString("en-GB")}
							</AddedDate>
						</ProfileHeader>

						<PermissionsSection>
							<h4>Permissions</h4>
							<PermissionsList>
								{selectedStaff.permissions?.map((p) => (
									<PermissionTag key={p}>
										{p.replace(/_/g, " ")}
									</PermissionTag>
								))}
							</PermissionsList>
						</PermissionsSection>

						<ActionButtonsGroup>
							{user?.tenant?.type === "ORGANIZATION" && (
								<AssignBtn
									onClick={() => setShowAssignModal(true)}
									disabled={!hasPermission("MANAGE_STAFF") || !selectedStaff?.permissions?.includes("EDUCATOR")}
								>
									Assign Classes
								</AssignBtn>
							)}
							<UpdateBtn
								onClick={() => setShowUpdateModal(true)}
								disabled={isSelf || !hasPermission("MANAGE_STAFF")}
							>
								Update Info
							</UpdateBtn>
							<ResetBtn
								onClick={() => setShowResetPasswordModal(true)}
								disabled={isSelf || !hasPermission("MANAGE_STAFF")}
							>
								Reset Password
							</ResetBtn>
							<DeleteBtn
								onClick={() => setShowAlert(true)}
								disabled={isSelf || !hasPermission("MANAGE_STAFF")}
							>
								<FontAwesomeIcon icon={faTrashAlt} />
							</DeleteBtn>
						</ActionButtonsGroup>
						{isSelf && (
							<ActionInfo>
								You cannot manage your own profile from here.
							</ActionInfo>
						)}
					</ProfileCard>
				)}
			</DetailsSection>
			{showModal && (
				<StaffModal
					onDismiss={() => setShowModal(false)}
					onStaffAdded={() => {
						setShowModal(false);
						loadStaff();
					}}
				/>
			)}
			{showBulkModal && (
				<BulkImportStaffModal
					onDismiss={() => setShowBulkModal(false)}
					onStaffAdded={() => {
						setShowBulkModal(false);
						loadStaff();
					}}
				/>
			)}
			{showUpdateModal && (
				<UpdateStaffModal
					onDismiss={() => setShowUpdateModal(false)}
					staffData={selectedStaff}
					onStaffUpdated={() => {
						setShowUpdateModal(false);
						loadStaff(selectedStaff.id);
					}}
				/>
			)}
			{showResetPasswordModal && (
				<ResetPasswordStaffModal
					onDismiss={() => setShowResetPasswordModal(false)}
					staffData={selectedStaff}
					onPasswordReset={() => {
						setShowResetPasswordModal(false);
						loadStaff();
					}}
				/>
			)}{" "}
			{showAssignModal && (
				<AssignClassesModal
					onDismiss={() => setShowAssignModal(false)}
					userTarget={selectedStaff}
					userType="STAFF"
				/>
			)}
			{showAlert && (
				<Alert
					title="Delete staff"
					message={`Are you sure you want to delete ${selectedStaff.name}?`}
					status="error"
					button="Delete"
					onClose={() => setShowAlert(false)}
					onContinue={handleDeleteStaff}
				/>
			)}
		</PageContainer>
	);
}

const PageContainer = styled.div`
	display: flex;
	height: 100vh;
	background-color: #fff;
`;

const StaffListSection = styled.div`
	flex: 1;
	border-right: 1px solid #d3d3d3;
	display: flex;
	flex-direction: column;
`;

const Header = styled.div`
	padding: 20px;
	border-bottom: 1px solid #d3d3d3;
`;

const TitleContainer = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 15px;
	h2 {
		font-size: 1.5rem;
		font-weight: 600;
		margin: 0;
	}
`;

const AddButton = styled.button`
	background-color: #a31d1d;
	color: white;
	border: none;
	width: 32px;
	height: 32px;
	border-radius: 6px;
	cursor: pointer;
	display: flex;
	align-items: center;
	justify-content: center;
	&:hover {
		background-color: #821616;
	}
`;

const HeaderActions = styled.div`
	display: flex;
	gap: 10px;
`;

const SearchWrapper = styled.div`
	position: relative;
	.search-icon {
		position: absolute;
		left: 10px;
		top: 50%;
		transform: translateY(-50%);
		color: #aaa;
	}
`;

const SearchInput = styled.input`
	width: 100%;
	padding: 10px 10px 10px 35px;
	border: 1px solid #838383;
	border-radius: 8px;
	outline: none;
`;

const ListBody = styled.div`
	flex: 1;
	overflow-y: auto;
`;

const StaffItem = styled.div`
	display: flex;
	align-items: center;
	padding: 15px 20px;
	border-bottom: 1px solid #d3d3d3;
	cursor: pointer;

	background-color: ${({ active }) =>
		active ? "var(--color-primary)" : "#fff"};

	color: ${({ active }) => (active ? "var(--color-background)" : "#222")};

	transition: all 0.2s ease;

	&:hover {
		background-color: ${({ active }) =>
		active ? "var(--color-primary)" : "#f5f5f5"};
		color: ${({ active }) => (active ? "var(--color-background)" : "#222")};
	}
	span {
		font-size: 1rem;
		font-weight: 500;
		color: inherit;
	}
`;

const SmallAvatarContainer = styled.div`
	display: flex;
	align-items: center;
	justify-content: center;
	width: 40px;
	height: 40px;
	background-color: #eaddff;
	border-radius: 50%;
	margin-right: 15px;
	flex-shrink: 0;
	position: relative;
	overflow: hidden;
	svg {
		font-size: 1.7rem;
		color: #4f378a;
		position: absolute;
		top: 10px;
	}
`;
const DetailsSection = styled.div`
	flex: 1;
	display: flex;
	justify-content: center;
	background-color: #fff;
	margin-top: 40px;
	h3 {
		color: black;
		font-size: 1.5rem;
		font-weight: 600;
	}
`;

const ProfileCard = styled.div`
	display: flex;
	flex-direction: column;
	align-items: center;
	width: 100%;
	max-width: 450px;
`;

const ProfileHeader = styled.div`
	text-align: center;
	margin-bottom: 30px;
`;

const LargeAvatarContainer = styled.div`
	display: flex;
	align-items: center;
	justify-content: center;
	width: 150px;
	height: 150px;
	background-color: #f49a9a;
	border-radius: 50%;
	margin: 0 auto 20px auto;
	overflow: hidden;
	position: relative;
	svg {
		font-size: 7rem;
		color: #a72222;
		position: absolute;
		top: 37px;
	}
`;

const StaffName = styled.h2`
	font-size: 26px;
	font-weight: 600;
	margin: 5px 0;
`;

const StaffEmail = styled.p`
	color: #838383;
	margin: 0;
`;

const AddedDate = styled.p`
	color: #838383;
	font-size: 13px;
	margin-top: 5px;
`;

const PermissionsSection = styled.div`
	width: 100%;
	margin-bottom: 30px;
	h4 {
		font-size: 16px;
		font-weight: 600;
		margin-bottom: 10px;
		color: #222;
		text-align: left;
	}
`;

const PermissionsList = styled.div`
	display: flex;
	flex-wrap: wrap;
	gap: 8px;
	justify-content: flex-start;
`;

const PermissionTag = styled.span`
	background-color: #f0f0f0;
	color: #444;
	padding: 4px 12px;
	border-radius: 16px;
	font-size: 13px;
	font-weight: 500;
	border: 1px solid #ddd;
`;

const ActionButtonsGroup = styled.div`
	display: flex;
	gap: 10px;
	width: 100%;
	justify-content: center;
`;

const ActionInfo = styled.p`
	color: #a31d1d;
	font-size: 13px;
	margin-top: 15px;
	font-weight: 500;
`;

const UpdateBtn = styled.button`
	background-color: #a31d1d;
	color: white;
	border: none;
	padding: 10px 20px;
	border-radius: 8px;
	flex: 2;
	cursor: pointer;
	&:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
`;

const ResetBtn = styled.button`
	background-color: white;
	border: 1px solid #838383;
	padding: 10px 20px;
	border-radius: 8px;
	flex: 2;
	cursor: pointer;
	&:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
`;

const AssignBtn = styled.button`
	background-color: white;
	border: 1px solid #838383;
	padding: 10px 20px;
	border-radius: 8px;
	flex: 2;
	cursor: pointer;
	&:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
	&:hover:not(:disabled) {
		background-color: #f5f5f5;
	}
`;

const DeleteBtn = styled.button`
	background-color: white;
	border: 1px solid #838383;
	padding: 10px 12px;
	border-radius: 8px;
	cursor: pointer;
	color: #666;
	&:hover:not(:disabled) {
		color: #a31d1d;
		border-color: #a31d1d;
	}
	&:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
`;

const EmptyState = styled.div`
	text-align: center;
	color: #777;
	p {
		padding-left: 20px;
		width: 70%;
		margin: 0 auto;
	}
`;
const LoadingWrapper = styled.div`
	display: flex;
	justify-content: center;
	align-items: center;
	height: 100vh;
	font-size: 60px;
`;
