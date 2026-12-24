/// <reference types="@citizenfx/server" />

const fs = require('fs');
const path = require('path');

// Base paths - write to own resource directory
// (chemin absolu : ne dépend ni du dossier de lancement de FXServer, ni de l'emplacement de [voltre])
const RESOURCE_PATH = path.resolve(GetResourcePath(GetCurrentResourceName()));
const IMAGES_PATH = `${RESOURCE_PATH}/images`;

// Délai avant de signaler qu'une capture n'est jamais revenue (le client abandonne après 20 s)
const CAPTURE_TIMEOUT = 20000;

// ============================================================================
// CACHE VERSION SYSTEM
// ============================================================================

let cacheVersion = Date.now();

function bumpCacheVersion() {
    cacheVersion = Date.now();
    emitNet('voltre:cache:versionChanged', -1, cacheVersion);
}

onNet('voltre:cache:requestVersion', () => {
    emitNet('voltre:cache:versionChanged', source, cacheVersion);
});

exports('getCacheVersion', () => cacheVersion);

// ============================================================================
// HELPERS
// ============================================================================

function ensureDir(dirPath) {
    try {
        if (!fs.existsSync(dirPath)) {
            fs.mkdirSync(dirPath, { recursive: true });
        }
    } catch(e) {
        console.error(`[voltre-cache] Failed to create dir: ${dirPath}`, e.message);
    }
}

// Dossier et profondeur du nom attendus pour chaque type d'image
//   clothing : "{gender}/{categorie}/{id}"
//   utils    : "{gender}/{utilsType}/{id_or_nameHash}" (ex: "female/tattoos/MP_Buis_F_Chest_000")
const IMAGE_TYPES = new Map([
    ['vehicle', { dir: 'vehicles', depth: 1 }],
    ['weapon', { dir: 'weapons', depth: 1 }],
    ['ped', { dir: 'peds', depth: 1 }],
    ['prop', { dir: 'props', depth: 1 }],
    ['clothing', { dir: 'clothes', depth: 3 }],
    ['utils', { dir: 'clothes/utils', depth: 3 }],
]);
// Lettres, chiffres, espace, _ - . + ; jamais de point au début (bloque « .. »)
const SAFE_SEGMENT = /^[\p{L}\p{N}_+-][\p{L}\p{N} _.+-]{0,79}$/u;

// Renvoie null si le type ou le nom envoyé par le client n'est pas valide
function getTargetPath(type, filename) {
    const target = IMAGE_TYPES.get(type);
    if (!target || typeof filename !== 'string') return null;
    const segments = filename.split('/');
    if (segments.length > target.depth || !segments.every(s => SAFE_SEGMENT.test(s))) return null;
    return `${IMAGES_PATH}/${target.dir}/${filename}.webp`;
}

// Permission DEV, vérifiée par voltre-core. En cas de doute, on refuse.
function isAllowed(src) {
    try {
        return exports['voltre-core'].CanUseImageMaker(src) === true;
    } catch(e) {
        console.error(`[voltre-cache] Permission check error: ${e.message}`);
        return false;
    }
}

// L'image arrive déjà recadrée, détourée et compressée en webp par la page NUI de voltre-deps
function saveImage(dataUri, finalPath) {
    try {
        const image = Buffer.from(dataUri.slice(dataUri.indexOf(',') + 1), 'base64');
        if (image.toString('latin1', 0, 4) !== 'RIFF' || image.toString('latin1', 8, 12) !== 'WEBP') {
            throw new Error('format reçu inattendu');
        }
        ensureDir(path.dirname(finalPath));
        fs.writeFileSync(finalPath, image);
        return true;
    } catch(e) {
        console.error(`[voltre-cache] Save error (${finalPath}): ${e.message}`);
        return false;
    }
}

// ============================================================================
// SCREENSHOT CAPTURE EVENT
// ============================================================================

onNet('voltre:imagemaker:capture', (type, filename, greenRemoval) => {
    const src = source;
    const targetPath = isAllowed(src) ? getTargetPath(type, filename) : null;
    if (!targetPath) {
        emitNet('voltre:imagemaker:captureResult', src, false, String(filename), String(type));
        return;
    }

    const timer = setTimeout(() => {
        console.error(`[voltre-cache] Aucune image reçue du joueur ${src} pour "${filename}" après ${CAPTURE_TIMEOUT / 1000} s (voir la console F8 du joueur)`);
    }, CAPTURE_TIMEOUT);

    try {
        // Pas de fileName : voltre-deps écrirait alors dans le dossier de voltre-cache,
        // ce que FXServer refuse entre deux ressources. L'image revient en data URI.
        exports['voltre-deps'].requestClientScreenshot(
            src,
            {
                encoding: 'webp',
                square: 768,
                greenRemoval: greenRemoval !== false,
            },
            (err, dataUri) => {
                clearTimeout(timer);
                if (err) {
                    console.error(`[voltre-cache] Screenshot error: ${err}`);
                    emitNet('voltre:imagemaker:captureResult', src, false, filename, type);
                    return;
                }

                const processed = saveImage(dataUri, targetPath);
                if (processed) bumpCacheVersion();
                emitNet('voltre:imagemaker:captureResult', src, processed, filename, type);
            }
        );
    } catch(e) {
        clearTimeout(timer);
        console.error(`[voltre-cache] Capture error: ${e.message}`);
        emitNet('voltre:imagemaker:captureResult', src, false, filename, type);
    }
});

// ============================================================================
// SCAN EXISTING IMAGES
// ============================================================================

function scanDirectory(dirPath, extension) {
    const results = [];
    try {
        if (!fs.existsSync(dirPath)) return results;
        const entries = fs.readdirSync(dirPath);
        for (const entry of entries) {
            if (entry.endsWith(extension) || entry.endsWith('.png') || entry.endsWith('.webp')) {
                results.push(entry.replace(/\.(png|webp|jpg)$/i, ''));
            }
        }
    } catch(e) {}
    return results;
}

function scanClothingDir(gender) {
    const basePath = `${IMAGES_PATH}/clothes/${gender}`;
    const result = {};
    try {
        if (!fs.existsSync(basePath)) return result;
        const categories = fs.readdirSync(basePath);
        for (const cat of categories) {
            const catPath = `${basePath}/${cat}`;
            try {
                const stat = fs.statSync(catPath);
                if (stat.isDirectory()) {
                    result[cat] = scanDirectory(catPath, '.webp');
                }
            } catch(e) {}
        }
    } catch(e) {}
    return result;
}

// Scan clothes/utils/{gender}/{type}/*.webp
//   Renvoie { hair: [...], beard: [...], tattoos: [nameHash, ...], ... }
function scanUtilsDir(gender) {
    const basePath = `${IMAGES_PATH}/clothes/utils/${gender}`;
    const result = {};
    try {
        if (!fs.existsSync(basePath)) return result;
        const types = fs.readdirSync(basePath);
        for (const type of types) {
            const typePath = `${basePath}/${type}`;
            try {
                const stat = fs.statSync(typePath);
                if (stat.isDirectory()) {
                    result[type] = scanDirectory(typePath, '.webp');
                }
            } catch(e) {}
        }
    } catch(e) {}
    return result;
}

onNet('voltre:imagemaker:scanImages', () => {
    const src = source;
    if (!isAllowed(src)) return;

    const data = {
        vehicles: scanDirectory(`${IMAGES_PATH}/vehicles`, '.webp'),
        weapons: scanDirectory(`${IMAGES_PATH}/weapons`, '.webp'),
        peds: scanDirectory(`${IMAGES_PATH}/peds`, '.webp'),
        props: scanDirectory(`${IMAGES_PATH}/props`, '.webp'),
        clothing: {
            male: scanClothingDir('male'),
            female: scanClothingDir('female'),
        },
        utils: {
            male: scanUtilsDir('male'),
            female: scanUtilsDir('female'),
        }
    };

    emitNet('voltre:imagemaker:scanResult', src, data);
});

// ============================================================================
// DELETE IMAGE
// ============================================================================

onNet('voltre:imagemaker:deleteImage', (type, filename) => {
    const src = source;
    const targetPath = isAllowed(src) ? getTargetPath(type, filename) : null;
    if (!targetPath) {
        emitNet('voltre:imagemaker:deleteResult', src, false, String(filename), String(type));
        return;
    }
    const pngPath = targetPath.replace(/\.webp$/, '.png');

    try {
        if (fs.existsSync(targetPath)) fs.unlinkSync(targetPath);
        if (fs.existsSync(pngPath)) fs.unlinkSync(pngPath);
        bumpCacheVersion();
        emitNet('voltre:imagemaker:deleteResult', src, true, filename, type);
    } catch(e) {
        emitNet('voltre:imagemaker:deleteResult', src, false, filename, type);
    }
});

console.log('[voltre-cache] Image server loaded');
