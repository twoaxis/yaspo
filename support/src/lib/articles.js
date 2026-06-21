import fs from 'fs';
import path from 'path';
import matter from 'gray-matter';

const contentDirectory = path.join(process.cwd(), 'content/articles');

export function getArticleSlugs(category) {
	const categoryDir = path.join(contentDirectory, category);
	if (!fs.existsSync(categoryDir)) return [];
	return fs.readdirSync(categoryDir).filter(file => file.endsWith('.mdx'));
}

export function getCategories() {
	if (!fs.existsSync(contentDirectory)) return [];
	return fs.readdirSync(contentDirectory).filter(file => {
		return fs.statSync(path.join(contentDirectory, file)).isDirectory();
	});
}

export function getArticleBySlug(category, slug) {
	const realSlug = slug.replace(/\.mdx$/, '');
	const fullPath = path.join(contentDirectory, category, `${realSlug}.mdx`);
	
	if (!fs.existsSync(fullPath)) return null;
	
	const fileContents = fs.readFileSync(fullPath, 'utf8');
	const { data, content } = matter(fileContents);

	return {
		slug: realSlug,
		category,
		...data,
		content
	};
}

export function getAllArticles() {
	const categories = getCategories();
	const articles = [];
	
	for (const category of categories) {
		const slugs = getArticleSlugs(category);
		for (const slug of slugs) {
			const article = getArticleBySlug(category, slug);
			if (article) articles.push(article);
		}
	}
	
	return articles;
}

export function getArticlesByCategory(category) {
	const slugs = getArticleSlugs(category);
	const articles = slugs.map(slug => getArticleBySlug(category, slug)).filter(Boolean);
	return articles;
}
