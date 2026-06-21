import { MDXRemote } from "next-mdx-remote/rsc";
import styles from "./article-content.module.css";

export default function ArticleContent({ article }) {
	return (
		<article className={styles.article}>
			<header className={styles.header}>
				<h1 className={styles.title}>{article.title}</h1>
				<p className={styles.description}>{article.description}</p>
			</header>
			<div className={styles.content}>
				<MDXRemote source={article.content} />
			</div>
		</article>
	);
}
