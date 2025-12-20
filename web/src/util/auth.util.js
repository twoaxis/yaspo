let logoutCallback = null;

export const onLogout = (cb) => {
	logoutCallback = cb;
}

export const logOut = () => logoutCallback;