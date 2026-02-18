import React from 'react'
import EmptyState from "../../../../common/notice/EmptyState";
import { faClipboardList } from "@fortawesome/free-solid-svg-icons";

export default function Quizzes() {
	return (
		<>
			<h2>Quizzes</h2>
			<EmptyState message="No quizzes" icon={faClipboardList} />
		</>
	)
}
