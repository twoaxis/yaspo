import { useEffect, useState } from "react";
import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faClock } from "@fortawesome/free-solid-svg-icons";
import { useNavigate } from "react-router-dom";
import Button from "../../../../../../common/input/Button";
import { trackEvent } from "../../../../../../../lib/analytics";

const DisabledButton = styled(Button)`
    background-color: #ccc;
    cursor: not-allowed;
    &:hover {
        background-color: #ccc;
        transform: none;
        box-shadow: none;
    }
`;

export default function StartQuizButton({ quiz }) {
    const navigate = useNavigate();
    const [timeLeft, setTimeLeft] = useState(null);
    const [isEnabled, setIsEnabled] = useState(false);
    const [hasEnded, setHasEnded] = useState(false);

    useEffect(() => {
        const checkTime = () => {
            const now = new Date();
            const start = quiz.starts_at ? new Date(quiz.starts_at) : null;
            const end = quiz.ends_at ? new Date(quiz.ends_at) : null;

            if (end && now > end) {
                setIsEnabled(false);
                setHasEnded(true);
                return;
            }

            if (!start || now >= start) {
                setIsEnabled(true);
                setTimeLeft(null);
            } else {
                setIsEnabled(false);
                setTimeLeft(start - now);
            }
        };

        checkTime();
        const interval = setInterval(checkTime, 1000);

        return () => clearInterval(interval);
    }, [quiz.starts_at, quiz.ends_at]);

    const formatTime = (ms) => {
        const seconds = Math.floor((ms / 1000) % 60);
        const minutes = Math.floor((ms / (1000 * 60)) % 60);
        const hours = Math.floor((ms / (1000 * 60 * 60)) % 24);
        const days = Math.floor(ms / (1000 * 60 * 60 * 24));

        if (days > 0) return `in ${days} day${days > 1 ? 's' : ''}`;
        if (hours > 0) return `in ${hours} hour${hours > 1 ? 's' : ''}`;
        if (minutes > 0) return `in ${minutes} minute${minutes > 1 ? 's' : ''}`;
        return `in ${seconds} second${seconds !== 1 ? 's' : ''}`;
    };

    if (hasEnded) {
        return (
            <DisabledButton disabled>
                <FontAwesomeIcon icon={faClock} style={{ marginRight: '8px' }} />
                Expired
            </DisabledButton>
        );
    }

    if (isEnabled) {
        return (
            <Button onClick={() => {
                trackEvent("start_quiz", { quiz_id: quiz.id });
                const classId = quiz.classId || quiz.class_id;
                navigate(`/student/classes/${classId}/quizzes/${quiz.id}/take`);
            }}>
                Start Quiz
            </Button>
        );
    }

    return (
        <DisabledButton disabled>
            <FontAwesomeIcon icon={faClock} style={{ marginRight: '8px' }} />
            Starts {timeLeft !== null ? formatTime(timeLeft) : ''}
        </DisabledButton>
    );
}
