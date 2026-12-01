#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT_DIR"

printf '%s\n' '==> PHP lint: production Theme tree'
mapfile -t production_php < <(
  {
    find . -maxdepth 1 -type f -name '*.php' -print
    for dir in inc template-parts patterns; do
      if [[ -d "$dir" ]]; then
        find "$dir" -type f -name '*.php' -print
      fi
    done
  } | LC_ALL=C sort -u
)

if [[ ${#production_php[@]} -eq 0 ]]; then
  echo 'FAIL: no production PHP files found' >&2
  exit 1
fi

for file in "${production_php[@]}"; do
  php -l "$file" >/dev/null
done
printf 'PASS: production PHP lint %s files\n' "${#production_php[@]}"

printf '%s\n' '==> Team member phone/Zalo RED-GREEN contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/team-member-contact-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/team-member-detail-phone-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/team-member-page-editor-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/team-list-name-typography-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/project-handoff-export-contract.php

printf '%s\n' '==> Deterministic package must not re-include generated build output'
python3 tests/offline/release-build-output-exclusion.py

printf '%s\n' '==> Retained core/static/security/package boundary chain'
bash scripts/verify-g3-core.sh

printf '%s\n' '==> D-065 reusable Theme release portability retention gate'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d065-release-portability-contract.php

printf '%s\n' '==> D-066 shipped presentation default and upgrade adoption gate'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d066-default-release-adoption-contract.php

run_contract_group() {
  local pattern="$1"
  local found=0
  local contract
  for contract in $pattern; do
    if [[ ! -f "$contract" ]]; then
      continue
    fi
    found=1
    php -d zend.assertions=1 -d assert.exception=1 "$contract"
  done
  if [[ "$found" -ne 1 ]]; then
    echo "FAIL: no contracts matched $pattern" >&2
    exit 1
  fi
}

printf '%s\n' '==> Retained v1.1 R1-R4 contracts'
run_contract_group 'tests/offline/r1-*.php'
run_contract_group 'tests/offline/r2-*.php'
run_contract_group 'tests/offline/r3-*.php'
run_contract_group 'tests/offline/r4-*.php'

printf '%s\n' '==> Core optional vertical catalog navigation contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/core-vertical-catalog-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/core-vertical-catalog-submenu-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d049-rail-header-hero-visual-parity-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d049-cross-page-header-parity-contract.php

printf '%s\n' '==> D-057/D-058 Digital 01 visual Header and native Landing CSS contracts'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d057-digital01-header-overlap-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d058-landing-fullwidth-inverse-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/digital01-process-link-contrast-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/digital01-woo-inline-cta-contrast-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/digital01-commercial-media-surface-contract.php

printf '%s\n' '==> D-060 authored About Showcase v2 surface-aware CSS contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d060-about-showcase-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d060-about-showcase-runtime.php

printf '%s\n' '==> Retained R5 Control Center contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/r5-control-center-static-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d050-customer-content-guide-contract.php

printf '%s\n' '==> Woo asset scope regression'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/w1-woocommerce-asset-scope-contract.php

printf '%s\n' '==> Woo native Single Product shell regression'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/woo-native-shell-integration-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/w2-swatch-image-thumbnail-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/woocommerce-loop-product-navigation-cta-contract.php

printf '%s\n' '==> R6 contracts'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/r6-asset-scope-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/r6-convertflow-asset-gate-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/w8-convertflow-sticky-submenu-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/r6-ci-trigger-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/r6-release-workflow-contract.php

printf '%s\n' '==> P2 Editorial Single-Post contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/editorial-single-post-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-article-reading-experience-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/shared-article-reading-layout-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-article-h2-wrap-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/article-navigation-widget-area-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/article-sidebar-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/article-sidebar-scrollbar-contract.php

printf '%s\n' '==> P3 Editorial Listing/Search contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/editorial-listing-search-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-category-archive-choice1-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/posts-page-listing-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/latest-posts-cards-presentation-contract.php

printf '%s\n' '==> X1 Comments Surface contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x1-comments-surface-contract.php

printf '%s\n' '==> X2 Search / 404 / Empty States contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x2-search-404-empty-contract.php

printf '%s\n' '==> X1/X2 retained workflow version ownership contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x1-x2-retained-workflow-ownership-contract.php

printf '%s\n' '==> X3 Media / Gallery / Embed contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x3-media-gallery-embed-contract.php

printf '%s\n' '==> Native Front Page nested Gutenberg wide alignment contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/frontpage-nested-alignwide-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/page-native-alignwide-form-layout-contract.php

printf '%s\n' '==> X4 Pagination & Navigation Completion contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x4-pagination-navigation-contract.php

printf '%s\n' '==> X4 retained workflow ownership contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x4-retained-workflow-ownership-contract.php

printf '%s\n' '==> X5 Native Form Controls contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x5-native-form-controls-contract.php

printf '%s\n' '==> X5 retained workflow ownership contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x5-retained-workflow-ownership-contract.php

printf '%s\n' '==> X6 Cross-surface QA & Release Closure contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-release-closure-contract.php

printf '%s\n' '==> X6 promotion-aware workflow ownership contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-promotion-workflow-boundary-contract.php

printf '%s\n' '==> Strict current-version technical release-candidate contract (nonpublishing)'
RELEASE_VERSION=$(sed -n 's/^Version:[[:space:]]*//p' style.css | head -n 1)
case "$RELEASE_VERSION" in
  1.3.91)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1391-release-candidate-contract.php
    ;;
  1.3.92)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1392-release-candidate-contract.php
    ;;
  1.3.93)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1393-release-candidate-contract.php
    ;;
  1.3.94)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1394-release-candidate-contract.php
    ;;
  1.3.95)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1395-release-candidate-contract.php
    ;;
  1.3.96)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1396-release-candidate-contract.php
    ;;
  1.3.97)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1397-release-candidate-contract.php
    ;;
  1.3.98)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1398-release-candidate-contract.php
    ;;
  1.3.99)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v1399-release-candidate-contract.php
    ;;
  1.3.100)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13100-release-candidate-contract.php
    ;;
  1.3.101)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13101-release-candidate-contract.php
    ;;
  1.3.102)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13102-release-candidate-contract.php
    ;;
  1.3.103)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13103-release-candidate-contract.php
    ;;
  1.3.104)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13104-release-candidate-contract.php
    ;;
  1.3.105)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13105-release-candidate-contract.php
    ;;
  1.3.106)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13106-release-candidate-contract.php
    ;;
  1.3.107)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13107-release-candidate-contract.php
    ;;
  1.3.108)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13108-release-candidate-contract.php
    ;;
  1.3.109)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13109-release-candidate-contract.php
    ;;
  1.3.110)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13110-release-candidate-contract.php
    ;;
  1.3.111)
    php -d zend.assertions=1 -d assert.exception=1 tests/offline/x6-v13111-release-candidate-contract.php
    ;;
  *)
    echo "FAIL: unsupported Theme release contract version $RELEASE_VERSION" >&2
    exit 1
    ;;
esac

printf '%s\n' '==> Preserve historical v1.3.91 publication failsafe contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d050-v1391-publication-contract.php

printf '%s\n' '==> Preserve owner-approved v1.3.92 publication workflow while keeping its exact version gate'
if [[ "$RELEASE_VERSION" == '1.3.92' ]]; then
  php -d zend.assertions=1 -d assert.exception=1 tests/offline/d050-v1392-publication-contract.php
else
  php -d zend.assertions=1 -d assert.exception=1 tests/offline/d050-v1392-historical-workflow-contract.php
fi

printf '%s\n' '==> Y1 Page Experience contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/y1-page-experience-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/wellness01-page-assets-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/r2-wellness01-pattern-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/r2-wellness01-ai-disclosure-layout-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-wellness01-library-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/page-full-bleed-sections-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/page-section-inner-width-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/fullwidth-shell-standard-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-solution-page-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-catalogue-shell-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-single-product-shell-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-homepage-rhythm-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-about-page-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-about-page-visual-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-about-page-balance-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-about-page-mobile-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/industrial01-project-page-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-services-root-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/service-detail-premium-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/service-detail-featured-no-upscale-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/service-card-consistency-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/y1-woocommerce-page-excerpt-regression-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/contact-page-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/rqa-contact-page-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/rqa-quote-page-balance-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/curtain01-published-css-scope-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d042-three-pilot-css-trigger-contract.php

printf '%s\n' '==> Y2 Professional Page Kits contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/y2-professional-page-kits-contract.php

printf '%s\n' '==> Shared Footer contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/footer-shared-visual-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/footer-core-universal-contract.php

printf '%s\n' '==> Y3 Footer System contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/y3-footer-system-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/professional-footer-mobile-spacing-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-footer-content-profile-contract.php

printf '%s\n' '==> Y4 Professional Services provisioning contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/y4-professional-services-provisioning-contract.php

printf '%s\n' '==> Y5 Client Delivery release contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/y5-client-delivery-release-contract.php

printf '%s\n' '==> P4 Native Editable Homepage blueprint contracts'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-blueprint-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-blueprint-asset-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-blueprint-control-center-contract.php

printf '%s\n' '==> Theme system typography contracts'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/typography-system-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/typography-hardcode-audit-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/typography-role-mapping-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/typography-token-cache-contract.php

printf '%s\n' '==> Homepage Composer + Law 01 contracts'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-composer-settings-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-content-map-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/team-directory-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-reference-team-illustration-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/team-provisioning-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/team-page-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/team-member-detail-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-team-authoring-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-team-parent-image-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-team-immediate-publish-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-team-directory-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-composer-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-control-center-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-surface-map-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-native-content-surface-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-process-faq-authoring-completeness-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-classic-faq-preview-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/d040-td1-template-library-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-extension-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-manifest-v2-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-manifest-v2-mapped-fallback-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-presentation-registry-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-library-manifest-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-composer-manifest-activation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-industrial01-map-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-authoring-manifest-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-homepage-assets-manifest-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-provisioning-bridge-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-three-pilot-regression-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/template-fourth-template-proof-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-backend-unified-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-curtain01-map-parity-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/curtain01-about-presentation-authoring-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/curtain01-rqa-landing-css-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-hero-library-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-design-hero-core-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-hero-source-parity-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-effective-source-parity-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-profile-facts-compat-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-profile-regression-restore-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-process-faq-source-compat-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-hero-frontend-layout-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-hero-header-gap-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/curtain01-cinematic-hero-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/curtain01-category-showcase-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/curtain01-desktop-heading-flow-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/curtain01-final-footer-contrast-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/curtain01-process-cover-contrast-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-law-01-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-law-01-premium-presentation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-law-01-client-ready-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-law-01-hero-backward-compat-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-law-01-visual-parity-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/homepage-law-01-profile-latest-visual-parity-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/law01-demo-missing-parts-contract.php

printf '%s\n' '==> Law Site Provisioning contracts'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-blueprint-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-complete-starter-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-activation-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-discovery-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-recommendations-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-starter-editorial-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-v1-1-plan-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-media-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-plan-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-runner-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-idempotency-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-readiness-contract.php
php -d zend.assertions=1 -d assert.exception=1 tests/offline/provisioning-admin-a11y-contract.php

printf '%s\n' '==> Classic Editor policy contract'
php -d zend.assertions=1 -d assert.exception=1 tests/offline/classic-editor-policy-contract.php

printf '%s\n' 'PASS: reusable v1 core verification'
