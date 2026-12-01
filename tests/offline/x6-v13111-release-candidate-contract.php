<?php
/**
 * AZnet Theme 1.3.111: bounded metadata promotion after merged WooCommerce
 * single-product .product_meta vertical stacking fix (PR #596).
 *
 * Technical release candidate only.
 */
declare(strict_types=1);

$root = dirname(__DIR__, 2);
$read = static function (string $path) use ($root): string {
    $data = @file_get_contents($root . '/' . $path);
    if (! is_string($data)) {
        fwrite(STDERR, "FAIL X6 1.3.111: missing {$path}\n");
        exit(1);
    }
    return $data;
};
$fail = static function (string $message): never {
    fwrite(STDERR, "FAIL X6 1.3.111: {$message}\n");
    exit(1);
};
$style = $read('style.css');
$boot = $read('functions.php');
$verify = $read('scripts/verify-v1-core.sh');
$workflow = $read('.github/workflows/x6-cross-surface-release.yml');
$wooProductCss = $read('assets/css/components/woocommerce-product.css');

if (! preg_match('/^Version:\s*1\.3\.111\s*$/m', $style)
    || ! str_contains($boot, "define( 'AZNET_THEME_VERSION', '1.3.111' );")) {
    $fail('style.css and functions.php must declare identical 1.3.111 metadata');
}
if (! str_contains($verify, '  1.3.110)')
    || ! str_contains($verify, 'tests/offline/x6-v13110-release-candidate-contract.php')
    || ! str_contains($verify, '  1.3.111)')
    || ! str_contains($verify, 'tests/offline/x6-v13111-release-candidate-contract.php')
    || ! str_contains($verify, 'FAIL: unsupported Theme release contract version')) {
    $fail('dispatcher must retain historical version and fail-closed default');
}
if (! str_contains($wooProductCss, '.single-product #main .product_meta > span')
    || ! str_contains($wooProductCss, 'flex-direction: column;')) {
    $fail('merged WooCommerce product_meta stacking fix missing');
}
$start = strrpos($workflow, '            1.3.111)');
$end = false === $start ? false : strpos($workflow, '            *)', $start);
if (false === $start || false === $end || $end <= $start
    || ! str_contains($workflow, '            1.3.110)')
    || ! str_contains($workflow, 'FAIL: unsupported X6 Theme version state')) {
    $fail('version 1.3.111 X6 promotion case or historical fail-closed case missing');
}
$block = substr($workflow, $start, $end - $start);
foreach ([
    'metadata_changes',
    'grep -Fxc -- "$expected"',
    'FAIL: X6 promoted metadata diff exceeds approved 1.3.111 boundary',
    '-Version: 1.3.110',
    '+Version: 1.3.111',
    "-    define( 'AZNET_THEME_VERSION', '1.3.110' );",
    "+    define( 'AZNET_THEME_VERSION', '1.3.111' );",
] as $marker) {
    if (! str_contains($block, $marker)) {
        $fail('strict metadata allowlist missing: ' . $marker);
    }
}
$regexStart = strpos($block, 'grep -Ev');
$regexEnd = false === $regexStart ? false : strpos($block, '|| true)', $regexStart);
if (false === $regexStart || false === $regexEnd) {
    $fail('strict metadata rejection pattern missing');
}
$allowedPattern = str_replace(chr(92), '', substr($block, $regexStart, $regexEnd - $regexStart));
if (! str_contains($allowedPattern, '1.3.110')
    || ! str_contains($allowedPattern, '1.3.111')
    || str_contains($allowedPattern, '1.3.109')) {
    $fail('allowlist must only permit version 1.3.110 to 1.3.111');
}
echo "PASS: AZnet Theme 1.3.111 release candidate\n";
