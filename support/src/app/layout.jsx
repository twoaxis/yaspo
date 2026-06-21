import "./globals.css";
import Header from "./_components/header/header";
import Footer from "./_components/footer/footer";
import { config } from '@fortawesome/fontawesome-svg-core'
import '@fortawesome/fontawesome-svg-core/styles.css'
config.autoAddCss = false

export const metadata = {
	title: "YASPO Support Center",
	description: "Find help articles, guides, and answers about using YASPO — the modern learning management system for institutions, educators, and students.",
	keywords: ["YASPO", "support", "help center", "LMS", "learning management system", "education"],
	openGraph: {
		title: "YASPO Support Center",
		description: "Find help articles, guides, and answers about using YASPO.",
		url: "https://support.twoaxis-yaspo.web.app",
		siteName: "YASPO Support",
		locale: "en_US",
		type: "website",
	},
	twitter: {
		card: "summary_large_image",
		title: "YASPO Support Center",
		description: "Find help articles, guides, and answers about using YASPO.",
	},
};

export default function RootLayout({ children }) {
	return (
		<html lang="en">
			<body>
				<Header />
				{children}
				<Footer />
			</body>
		</html>
	);
}
