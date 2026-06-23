import Link from "next/link";
import styles from "./category-list.module.css";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faRocket,
	faGraduationCap,
	faChalkboardTeacher,
	faUserCog,
	faWrench,
	faFileContract,
	faQuestionCircle,
	faBook,
	faArrowRight,
} from "@fortawesome/free-solid-svg-icons";

const categoryMeta = {
	"getting-started": { icon: faRocket, color: "#10B981", label: "Getting Started" },
	"student-guide": { icon: faGraduationCap, color: "#F59E0B", label: "Student Guide" },
	"instructor-guide": { icon: faChalkboardTeacher, color: "#3B82F6", label: "Instructor Guide" },
	"account-management": { icon: faUserCog, color: "#6366F1", label: "Account Management" },
	"troubleshooting": { icon: faWrench, color: "#EF4444", label: "Troubleshooting" },
	"platform-policies": { icon: faFileContract, color: "#8B5CF6", label: "Platform Policies" },
	"frequently-asked-questions": { icon: faQuestionCircle, color: "#14B8A6", label: "Frequently Asked Questions" },
};

const formatCategoryName = (category) => {
	if (categoryMeta[category]) return categoryMeta[category].label;
	return category.split("-").map(w => w.charAt(0).toUpperCase() + w.slice(1)).join(" ");
};

export default function CategoryList({ categories, articles }) {
	return (
		<section className={styles.categorySection}>
			<div className="container">
				<div className={styles.sectionHeader}>
					<h2 className={styles.sectionTitle}>Browse by Category</h2>
					<p className={styles.sectionSubtitle}>
						Find help articles organized by topic to quickly get the answers you need.
					</p>
				</div>
				<div className={styles.grid}>
					{categories.map((category) => {
						const meta = categoryMeta[category] || { icon: faBook, color: "#A72222" };
						const categoryArticles = articles.filter(a => a.category === category);
						return (
							<div key={category} className={styles.categoryCard}>
								<div className={styles.cardHeader}>
									<div
										className={styles.iconCircle}
										style={{ background: `${meta.color}15`, color: meta.color }}
									>
										<FontAwesomeIcon icon={meta.icon} />
									</div>
									<div>
										<h3 className={styles.categoryTitle}>{formatCategoryName(category)}</h3>
										<span className={styles.articleCount}>{categoryArticles.length} article{categoryArticles.length !== 1 ? 's' : ''}</span>
									</div>
								</div>
								<ul className={styles.articleList}>
									{categoryArticles.slice(0, 4).map(article => (
										<li key={article.slug}>
											<Link href={`/${category}/${article.slug}`} className={styles.articleLink}>
												<span>{article.title}</span>
												<FontAwesomeIcon icon={faArrowRight} className={styles.articleArrow} />
											</Link>
										</li>
									))}
								</ul>
								{categoryArticles.length > 4 && (
									<Link href={`/${category}/${categoryArticles[0].slug}`} className={styles.viewAll}>
										View all {categoryArticles.length} articles
									</Link>
								)}
							</div>
						);
					})}
				</div>
			</div>
		</section>
	);
}
