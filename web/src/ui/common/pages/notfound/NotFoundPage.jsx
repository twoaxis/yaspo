import React from 'react';
import styled from 'styled-components';
import { Link } from 'react-router-dom';
import Button from '../../../common/input/Button';

const Container = styled.div`
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	height: 100vh;
	text-align: center;
	background-color: var(--color-background);
`;

const ErrorCode = styled.h1`
	font-size: 120px;
	color: var(--color-primary);
	margin: 0;
	font-family: 'Knewave', system-ui;
`;

const Message = styled.h2`
	font-size: 24px;
	margin-bottom: 20px;
`;

const Description = styled.p`
	color: #666;
	margin-bottom: 30px;
	max-width: 400px;
	line-height: 1.6;
`;

export default function NotFoundPage() {
	return (
		<Container>
			<ErrorCode>404</ErrorCode>
			<Message>Page Not Found</Message>
			<Description>
				The page you are looking for might have been removed, had its name changed, or is temporarily unavailable.
			</Description>
			<Link to="/" style={{ textDecoration: 'none' }}>
				<Button>Go to Homepage</Button>
			</Link>
		</Container>
	);
}
