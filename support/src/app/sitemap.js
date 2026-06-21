import { getAllArticles } from "../lib/articles";

export const dynamic = "force-static";

export default function sitemap() {
	const baseUrl = "https://support.twoaxis-yaspo.web.app";
	const articles = getAllArticles();

	const articleUrls = articles.map((article) => ({
		url: `${baseUrl}/${article.category}/${article.slug}`,
		lastModified: new Date(),
		changeFrequency: "weekly",
		priority: 0.8,
	}));

	return [
		{
			url: baseUrl,
			lastModified: new Date(),
			changeFrequency: "daily",
			priority: 1,
		},
		...articleUrls,
	];
}
