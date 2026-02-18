import React from "react";
import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";

const Container = styled.div`
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 60px 40px;
    color: #666;
    text-align: center;
    width: 100%;
    box-sizing: border-box;
`;

const Message = styled.p`
    font-size: 18px;
    margin-top: 15px;
    font-weight: 500;
`;

export default function EmptyState({ message, icon }) {
    return (
        <Container>
            {icon && <FontAwesomeIcon icon={icon} size="3x" color="#ccc" />}
            <Message>{message}</Message>
        </Container>
    );
}
