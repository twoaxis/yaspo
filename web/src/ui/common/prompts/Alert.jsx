import React from "react";
import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faTimes,
	faTrashAlt,
	faExclamationTriangle,
	faCheckCircle,
} from "@fortawesome/free-solid-svg-icons";
import { SkeletonCard } from "../skeleton/Skeleton.jsx";

export default function ConfirmModal({
	title,
	message,
	status = "error",
	button = "Delete",
	loading = false,
	onClose,
	onContinue,
}) {
	const getIcon = () => {
		switch (status) {
			case "success":
				return faCheckCircle;
			case "warning":
				return faExclamationTriangle;
			default:
				return faTrashAlt;
		}
	};

	return (
		<Overlay onClick={onClose}>
			<Card onClick={(e) => e.stopPropagation()}>
				<CloseWrapper role="button" aria-label="Close modal" onClick={onClose}>
					<FontAwesomeIcon icon={faTimes} />
				</CloseWrapper>

				{loading ? (
					<SkeletonCard height="140px" />
				) : (
					<>
						<IconWrapper status={status}>
							<FontAwesomeIcon icon={getIcon()} />
						</IconWrapper>

						<Title>{title}</Title>
						<Message>{message}</Message>

						<Buttons>
							<Button onClick={onClose}>Cancel</Button>
							<Button variant={status} onClick={onContinue}>
								{button}
							</Button>
						</Buttons>
					</>
				)}
			</Card>
		</Overlay>
	);
}

const Overlay = styled.div`
	position: fixed;
	inset: 0;
	background: rgba(0, 0, 0, 0.45);
	display: flex;
	align-items: center;
	justify-content: center;
	z-index: 999;
`;

const Card = styled.div`
	background: white;
	width: 400px;
	padding: 24px;
	border-radius: 12px;
	text-align: center;
	position: relative;
`;

const CloseWrapper = styled.div`
	position: absolute;
	top: 12px;
	right: 12px;
	font-size: 20px;
	color: #999;
	cursor: pointer;
	&:hover {
		color: #333;
	}
`;

const IconWrapper = styled.div`
	font-size: 48px;
	margin-bottom: 16px;
	color: ${({ status }) =>
		status === "success"
			? "#28a745"
			: status === "warning"
				? "#f0ad4e"
				: "#a72222"};
`;

const Title = styled.p`
	font-size: 18px;
	font-weight: 600;
	color: #111;
	margin-bottom: 6px;
`;

const Message = styled.p`
	font-size: 14px;
	color: #666;
	margin-bottom: 32px;
	padding: 0 10px;
`;

const Buttons = styled.div`
	display: flex;
	gap: 12px;
`;

const Button = styled.button`
	flex: 1;
	padding: 14px;
	font-size: 16px;
	font-weight: 600;
	border-radius: 6px;
	border: none;
	cursor: pointer;
	transition: opacity 0.2s;

	background: ${({ variant }) =>
		variant === "error"
			? "#a72222"
			: variant === "warning"
				? "#f0ad4e"
				: "#28a745"};

	color: white;

	&:first-child {
		background: #eee;
		color: #333;
	}

	&:hover {
		opacity: 0.9;
	}
`;
