import Link from "next/link";
import styles from "./sidebar.module.css";

const formatCategoryName = (category) => {
	return category.split('-').map(word => word.charAt(0).toUpperCase() + word.slice(1)).join(' ');
};

export default function Sidebar({ currentArticle, relatedArticles }) {
	return (
		<aside className={styles.sidebar}>
			<h3 className={styles.title}>In {formatCategoryName(currentArticle.category)}</h3>
			<ul className={styles.articleList}>
				{relatedArticles.map((article) => (
					<li key={article.slug}>
						<Link 
							href={`/${article.category}/${article.slug}`}
							className={`${styles.link} ${article.slug === currentArticle.slug ? styles.active : ''}`}
						>
							{article.title}
						</Link>
					</li>
				))}
			</ul>
		</aside>
	);
}
