-- ============================================================================
-- TUTORIAL SYSTEM - Configuration
-- Tutoriel 100% informatif (tablette écrite) : aucun déplacement, aucun objet,
-- aucune interaction en jeu n'est demandé au joueur.
-- ============================================================================

Config.Tutorial = {
    enabled = true,

    -- ============================================================================
    -- METIERS PRESENTES DANS L'ECRAN "PREMIERS PAS"
    -- ============================================================================
    jobs = {
        { name = "Bûcheron", description = "Coupez du bois et vendez-le. Un travail physique mais bien payé." },
        { name = "Pêcheur", description = "Pêchez des poissons et revendez-les au marché." },
        { name = "Nettoyeur de piscine", description = "Nettoyez les piscines des habitants. Simple et efficace." },
    },

    -- ============================================================================
    -- MISC SETTINGS
    -- ============================================================================
    discordLink = "discord.gg/WNSxPDC8cb",
}
