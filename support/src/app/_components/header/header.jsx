import Link from "next/link";
import styles from "./header.module.css";

export default function Header() {
	return (
		<header className={styles.header}>
			<div className={`container ${styles.headerContainer}`}>
				<Link href="/" className={styles.logoLink}>
					<span className={styles.title}>YASPO</span>
					<span className={styles.badge}>Support</span>
				</Link>
				<nav className={styles.nav}>
					<Link href="/" className={styles.navLink}>Home</Link>
					<a href="https://twoaxis-yaspo.web.app" className={styles.navLink} target="_blank" rel="noopener noreferrer">Back to App</a>
				</nav>
			</div>
		</header>
	);
}
