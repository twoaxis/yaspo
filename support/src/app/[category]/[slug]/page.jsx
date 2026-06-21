import { getAllArticles, getArticleBySlug, getArticlesByCategory } from "../../../lib/articles";
import ArticleContent from "./_components/article-content/article-content";
import Sidebar from "./_components/sidebar/sidebar";
import Breadcrumb from "./_components/breadcrumb/breadcrumb";
import { notFound } from "next/navigation";
import styles from "./page.module.css";

export function generateStaticParams() {
	const articles = getAllArticles();
	return articles.map((article) => ({
		category: article.category,
		slug: article.slug,
	}));
}

export async function generateMetadata({ params }) {
	const { category, slug } = await params;
	const article = getArticleBySlug(category, slug);

	if (!article) {
		return { title: "Article Not Found" };
	}

	return {
		title: `${article.title} | YASPO Support`,
		description: article.description,
		keywords: [article.title, category.replace("-", " "), "YASPO", "support", "help"],
		openGraph: {
			title: `${article.title} | YASPO Support`,
			description: article.description,
			type: "article",
		},
		twitter: {
			card: "summary",
			title: `${article.title} | YASPO Support`,
			description: article.description,
		},
	};
}

export default async function ArticlePage({ params }) {
	const { category, slug } = await params;
	const article = getArticleBySlug(category, slug);

	if (!article) {
		notFound();
	}

	const relatedArticles = getArticlesByCategory(category);

	return (
		<main className="container">
			<Breadcrumb category={category} title={article.title} />
			<div className={styles.layout}>
				<div className={styles.mainContent}>
					<ArticleContent article={article} />
				</div>
				<div className={styles.sidebar}>
					<Sidebar currentArticle={article} relatedArticles={relatedArticles} />
				</div>
			</div>
		</main>
	);
}
