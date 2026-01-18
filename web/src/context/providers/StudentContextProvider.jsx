import React, { useEffect, useState } from "react";
import StudentService from "../../services/student.service";
import StudentContext from "../StudentContext";

export default function StudentContextProvider({ children }) {
	const [ students, setStudents ] = useState([]);
	const studentservice = new StudentService();

	const fetchStudents = async () => {
		setStudents(await studentservice.getStudents());
	};

	useEffect(() => {
		fetchStudents();
	}, []);

	return (
		<StudentContext.Provider value={{ students, setStudents, fetchStudents }}>
			{children}
		</StudentContext.Provider>
	);
}
