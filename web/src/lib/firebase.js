import { initializeApp } from "firebase/app";
import { getAnalytics } from "firebase/analytics";

const firebaseConfig = {
	apiKey: "AIzaSyC_L9KZRslMF9qRs1TO0q6mjmSeYjEjLQQ",
	authDomain: "twoaxis-yaspo.firebaseapp.com",
	projectId: "twoaxis-yaspo",
	storageBucket: "twoaxis-yaspo.firebasestorage.app",
	messagingSenderId: "296905451129",
	appId: "1:296905451129:web:76efb72bc7e762e4b4d6a8",
	measurementId: "G-ZLYTRNL9JF"
};

const app = initializeApp(firebaseConfig);
const analytics = getAnalytics(app);

export { analytics };
export default app;