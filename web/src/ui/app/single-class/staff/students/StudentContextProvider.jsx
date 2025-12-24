import React, { useEffect, useState } from "react";
import StudentService from "../../../../../services/student.service";
import StudentContext from "../../../../../context/StudentContext";

export default function StudentContextProvider({ children }) {
	const [pupil, setpupil] = useState([]);
	const studentservice = new StudentService();

	const fetchStudents = async () => {
		setpupil(await studentservice.getStudents());
	};

	useEffect(() => {
		fetchStudents();
	}, []);

	return (
		<StudentContext.Provider value={{ pupil, setpupil, fetchStudents }}>
			{children}
		</StudentContext.Provider>
	);
}
