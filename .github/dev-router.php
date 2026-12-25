<?php
// Local dev router for dev-server.sh / dev-server.bat (never deployed: GitHub Pages leaves
// .github/ out). Serves the folder the way GitHub Pages does (/changelog -> changelog.html,
// /sitemap -> /sitemap/, the 404 page for anything missing) and, unless --no-dev-mode, answers
// /assets/dev-mode.js with `window.SITE_DEV_MODE = true` so the pages show the dev banner.
//
// A local copy is never the live site, so it keeps itself out of search results: every response
// carries `X-Robots-Tag: noindex, nofollow`, every page gets a `<meta name="robots">` tag with the
// same, and /robots.txt allows crawling (so crawlers can see the noindex) without advertising the
// sitemap. The committed robots.txt and pages, which GitHub Pages serves, stay as live needs them.
$root = rtrim($_SERVER['DOCUMENT_ROOT'], '/\\');
$path = rawurldecode((string) parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));

header('X-Robots-Tag: noindex, nofollow');

function send_html(string $file): bool
{
    header('Content-Type: text/html; charset=utf-8');
    $html = (string) file_get_contents($file);
    $meta = '<meta name="robots" content="noindex, nofollow">';
    echo preg_replace('/<head(\s[^>]*)?>/i', '$0' . "\n    " . $meta, $html, 1);
    return true;
}

function send_file(string $file): bool
{
    // Served here rather than by PHP's built-in server, which would drop the X-Robots-Tag header.
    $types = [
        'css' => 'text/css; charset=utf-8', 'js' => 'application/javascript; charset=utf-8',
        'json' => 'application/json', 'webmanifest' => 'application/manifest+json',
        'xml' => 'application/xml; charset=utf-8', 'txt' => 'text/plain; charset=utf-8',
        'svg' => 'image/svg+xml', 'png' => 'image/png', 'jpg' => 'image/jpeg', 'jpeg' => 'image/jpeg',
        'gif' => 'image/gif', 'webp' => 'image/webp', 'ico' => 'image/x-icon',
        'woff' => 'font/woff', 'woff2' => 'font/woff2', 'mp4' => 'video/mp4', 'webm' => 'video/webm',
    ];
    $ext = strtolower(pathinfo($file, PATHINFO_EXTENSION));
    header('Content-Type: ' . ($types[$ext] ?? 'application/octet-stream'));
    header('Content-Length: ' . filesize($file));
    readfile($file);
    return true;
}

if ($path === '/robots.txt') {
    header('Content-Type: text/plain; charset=utf-8');
    echo "User-agent: *\nAllow: /\n";
    return true;
}

if ($path === '/assets/dev-mode.js' && getenv('DEV_MODE') === '1') {
    header('Content-Type: application/javascript; charset=utf-8');
    header('Cache-Control: no-store');
    echo "window.SITE_DEV_MODE = true;\n";
    return true;
}

if (strpos($path, '..') !== false) {
    http_response_code(400);
    return true;
}

$file = $root . $path;
if (is_file($file)) {
    return substr($path, -5) === '.html' ? send_html($file) : send_file($file);
}
if (substr($path, -1) !== '/' && is_file($file . '.html')) {
    return send_html($file . '.html');
}
if (is_dir($file) && is_file(rtrim($file, '/') . '/index.html')) {
    if (substr($path, -1) !== '/') {
        header('Location: ' . $path . '/', true, 301);
        return true;
    }
    return send_html(rtrim($file, '/') . '/index.html');
}
http_response_code(404);
if (is_file($root . '/404.html')) {
    send_html($root . '/404.html');
}
return true;
