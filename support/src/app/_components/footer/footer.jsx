import styles from "./footer.module.css";

export default function Footer() {
	return (
		<footer className={styles.footer}>
			<h1 className={styles.title}>YASPO Support</h1>
			<div className={styles.byline}>
				<p>A TwoAxis Project</p>
			</div>
			<p className={styles.copyright}>(c) TwoAxis {new Date().getFullYear()}. All Rights Reserved.</p>
		</footer>
	);
}
