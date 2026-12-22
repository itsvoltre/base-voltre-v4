/// <reference types="@citizenfx/server" />

const IJS = require('./image-js.js');
const fs = require('fs');
const path = require('path');

// Base paths - write to own resource directory
// (chemin absolu : ne dépend ni du dossier de lancement de FXServer, ni de l'emplacement de [voltre])
const RESOURCE_PATH = path.resolve(GetResourcePath(GetCurrentResourceName()));
const IMAGES_PATH = `${RESOURCE_PATH}/images`;
const TEMP_PATH = `${RESOURCE_PATH}/temp`;

// Délai avant de signaler qu'une capture n'est jamais revenue (le client abandonne après 10 s)
const CAPTURE_TIMEOUT = 10000;

// Ensure temp directory exists
try { if (!fs.existsSync(TEMP_PATH)) fs.mkdirSync(TEMP_PATH, { recursive: true }); } catch(e) {}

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

function getTargetPath(type, filename) {
    switch(type) {
        case 'vehicle':
            return `${IMAGES_PATH}/vehicles/${filename}.webp`;
        case 'weapon':
            return `${IMAGES_PATH}/weapons/${filename}.webp`;
        case 'ped':
            return `${IMAGES_PATH}/peds/${filename}.webp`;
        case 'prop':
            return `${IMAGES_PATH}/props/${filename}.webp`;
        case 'clothing':
            return `${IMAGES_PATH}/clothes/${filename}.webp`;
        case 'utils':
            // filename contient déjà "{gender}/{utilsType}/{id_or_nameHash}"
            // ex: "male/hair/12" ou "female/tattoos/MP_Buis_F_Chest_000"
            return `${IMAGES_PATH}/clothes/utils/${filename}.webp`;
        default:
            return `${TEMP_PATH}/${filename}.webp`;
    }
}

async function processAndSave(dataUri, finalPath, greenRemoval) {
    try {
        const input = Buffer.from(dataUri.slice(dataUri.indexOf(',') + 1), 'base64');
        const image = await IJS.Image.load(input);

        // Crop to center-right region
        const cropX = Math.floor(image.width / 4.5);
        const cropWidth = Math.min(image.height, image.width - cropX);
        const cropped = image.crop({ x: cropX, width: cropWidth });

        if (greenRemoval) {
            // Remove green screen pixels
            for (let x = 0; x < cropped.width; x++) {
                for (let y = 0; y < cropped.height; y++) {
                    const px = cropped.getPixelXY(x, y);
                    const r = px[0], g = px[1], b = px[2];
                    if (g > r + b) {
                        cropped.setPixelXY(x, y, [255, 255, 255, 0]);
                    }
                }
            }
        }

        // Save as PNG (image-js outputs PNG; CEF detects format from magic bytes)
        ensureDir(path.dirname(finalPath));
        const pngBuffer = cropped.toBuffer({ format: 'png' });
        fs.writeFileSync(finalPath, pngBuffer);

        return true;
    } catch(e) {
        console.error(`[voltre-cache] Process error (${finalPath}): ${e.message}`);
        return false;
    }
}

// ============================================================================
// SCREENSHOT CAPTURE EVENT
// ============================================================================

onNet('voltre:imagemaker:capture', async (type, filename, greenRemoval) => {
    const src = source;
    const targetPath = getTargetPath(type, filename);

    const timer = setTimeout(() => {
        console.error(`[voltre-cache] Aucune image reçue du joueur ${src} pour "${filename}" après ${CAPTURE_TIMEOUT / 1000} s (envoi HTTP vers voltre-deps bloqué ou en erreur)`);
    }, CAPTURE_TIMEOUT);

    try {
        // Pas de fileName : voltre-deps écrirait alors dans le dossier de voltre-cache,
        // ce que FXServer refuse entre deux ressources. L'image revient en data URI.
        exports['screenshot-basic'].requestClientScreenshot(
            src,
            {
                encoding: 'png',
                quality: 1.0,
            },
            async (err, dataUri) => {
                clearTimeout(timer);
                if (err) {
                    console.error(`[voltre-cache] Screenshot error: ${err}`);
                    emitNet('voltre:imagemaker:captureResult', src, false, filename, type);
                    return;
                }

                const processed = await processAndSave(dataUri, targetPath, greenRemoval !== false);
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
    const targetPath = getTargetPath(type, filename);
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
