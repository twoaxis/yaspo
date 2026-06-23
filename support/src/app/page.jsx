import { getAllArticles, getCategories } from "../lib/articles";
import Hero from "./_components/hero/hero";
import CategoryList from "./_components/category-list/category-list";
import CtaBanner from "./_components/cta-banner/cta-banner";

export default function Home() {
	const allArticles = getAllArticles();
	const categories = getCategories();

	return (
		<main>
			<Hero allArticles={allArticles} />
			<CategoryList categories={categories} articles={allArticles} />
			<CtaBanner />
		</main>
	);
}
