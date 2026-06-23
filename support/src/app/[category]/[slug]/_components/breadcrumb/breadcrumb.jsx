import Link from "next/link";
import styles from "./breadcrumb.module.css";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faChevronRight, faHome } from "@fortawesome/free-solid-svg-icons";

const formatCategoryName = (category) => {
	return category.split("-").map(w => w.charAt(0).toUpperCase() + w.slice(1)).join(" ");
};

export default function Breadcrumb({ category, title }) {
	return (
		<nav className={styles.breadcrumb} aria-label="Breadcrumb">
			<Link href="/" className={styles.link}>
				<FontAwesomeIcon icon={faHome} className={styles.homeIcon} />
				<span>Home</span>
			</Link>
			<FontAwesomeIcon icon={faChevronRight} className={styles.separator} />
			<span className={styles.link}>{formatCategoryName(category)}</span>
			<FontAwesomeIcon icon={faChevronRight} className={styles.separator} />
			<span className={styles.current}>{title}</span>
		</nav>
	);
}
