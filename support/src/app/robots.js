export const dynamic = "force-static";

export default function robots() {
	return {
		rules: {
			userAgent: "*",
			allow: "/",
		},
		sitemap: "https://support.twoaxis-yaspo.web.app/sitemap.xml",
	};
}
