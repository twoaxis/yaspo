import styles from "./cta-banner.module.css";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faEnvelope, faArrowRight } from "@fortawesome/free-solid-svg-icons";

export default function CtaBanner() {
	return (
		<section className={styles.cta}>
			<div className={`container ${styles.ctaInner}`}>
				<div className={styles.ctaContent}>
					<div className={styles.iconBox}>
						<FontAwesomeIcon icon={faEnvelope} />
					</div>
					<div>
						<h2 className={styles.ctaTitle}>Still need help?</h2>
						<p className={styles.ctaText}>
							Can&apos;t find what you&apos;re looking for? Our support team is ready to assist you with any questions about YASPO.
						</p>
					</div>
				</div>
				<a href="mailto:support@twoaxis-yaspo.web.app" className={styles.ctaButton}>
					Contact Support
					<FontAwesomeIcon icon={faArrowRight} className={styles.ctaArrow} />
				</a>
			</div>
		</section>
	);
}
