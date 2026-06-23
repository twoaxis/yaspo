"use client";
import { useState } from "react";
import styles from "./hero.module.css";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faMagnifyingGlass, faArrowRight } from "@fortawesome/free-solid-svg-icons";
import Link from "next/link";

export default function Hero({ allArticles }) {
	const [searchQuery, setSearchQuery] = useState("");
	const [isFocused, setIsFocused] = useState(false);

	const filteredArticles = allArticles.filter(article => {
		if (!searchQuery) return false;
		const q = searchQuery.toLowerCase();
		return article.title.toLowerCase().includes(q) ||
			   article.description.toLowerCase().includes(q);
	});

	const showResults = searchQuery && isFocused;

	return (
		<section className={styles.hero}>
			<div className={styles.bgPattern}></div>
			<div className={styles.bgGlow1}></div>
			<div className={styles.bgGlow2}></div>
			<div className={`container ${styles.heroInner}`}>
				<span className={styles.eyebrow}>YASPO Support Center</span>
				<h1 className={styles.heroTitle}>
					How can we <span className={styles.highlight}>help</span> you?
				</h1>
				<p className={styles.heroSubtitle}>
					Search our knowledge base or browse categories below to find the answers you need.
				</p>
				<div className={styles.searchContainer}>
					<div className={`${styles.searchInputWrapper} ${isFocused ? styles.searchFocused : ''}`}>
						<FontAwesomeIcon icon={faMagnifyingGlass} className={styles.searchIcon} />
						<input
							type="text"
							className={styles.searchInput}
							placeholder="Search articles, guides, and more..."
							value={searchQuery}
							onChange={(e) => setSearchQuery(e.target.value)}
							onFocus={() => setIsFocused(true)}
							onBlur={() => setTimeout(() => setIsFocused(false), 200)}
						/>
					</div>
					{showResults && (
						<div className={styles.searchResults}>
							{filteredArticles.length > 0 ? (
								filteredArticles.slice(0, 5).map(article => (
									<Link key={`${article.category}-${article.slug}`} href={`/${article.category}/${article.slug}`} className={styles.searchResultItem}>
										<div className={styles.resultContent}>
											<h4>{article.title}</h4>
											<p>{article.description}</p>
										</div>
										<FontAwesomeIcon icon={faArrowRight} className={styles.resultArrow} />
									</Link>
								))
							) : (
								<div className={styles.noResults}>
									<p>No articles found for &ldquo;{searchQuery}&rdquo;</p>
								</div>
							)}
						</div>
					)}
				</div>
				<div className={styles.quickLinks}>
					<span className={styles.quickLabel}>Popular:</span>
					<Link href="/getting-started/signing-up" className={styles.quickLink}>Getting Started</Link>
					<Link href="/students/taking-quizzes" className={styles.quickLink}>Taking Quizzes</Link>
					<Link href="/educators/creating-quizzes" className={styles.quickLink}>Creating Quizzes</Link>
				</div>
			</div>
		</section>
	);
}
