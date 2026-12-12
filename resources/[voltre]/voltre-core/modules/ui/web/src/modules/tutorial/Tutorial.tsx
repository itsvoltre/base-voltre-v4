import React, { useState, useEffect, useCallback, useMemo } from 'react';
import { generateAccentVars } from '@/utils/accentColors';
import { Icon, KeyCap } from '@/kit';
import './Tutorial.css';
import './TutorialV3.gen.css';
import './TutorialV3.css';

const GetParentResourceName = () => 'voltre-core';

// ============================================================================
// TYPES
// ============================================================================

interface TutorialProps {
  visible: boolean;
  onClose: () => void;
  primaryColor: string;
  serverConfig: {
    serverName: string;
    serverIcon: string;
  };
}

interface StepContent {
  title: string;
  subtitle?: string;
  icon: React.ReactNode;
  content: React.ReactNode;
  actions?: { label: string; action: string; icon?: React.ReactNode; variant?: 'primary' | 'secondary' | 'danger'; data?: Record<string, any> }[];
  progress?: number;
}

type TutorialPath = 'legal' | 'illegal' | null;

const nuiCallback = async (event: string, data: Record<string, any> = {}) => {
  try {
    await fetch(`https://${GetParentResourceName()}/${event}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data),
    });
  } catch (e) {
    // silent
  }
};

// ============================================================================
// COMPONENT
// ============================================================================

const Tutorial: React.FC<TutorialProps> = ({ visible, onClose, primaryColor, serverConfig }) => {
  const tutorialAccentVars = useMemo(() => generateAccentVars('--tutorial-accent', primaryColor), [primaryColor]);
  const [currentStep, setCurrentStep] = useState<string>('welcome');
  const [path, setPath] = useState<TutorialPath>(null);
  const [hiding, setHiding] = useState(false);
  const [animating, setAnimating] = useState(false);
  const [discordLink, setDiscordLink] = useState('');
  const [jobs, setJobs] = useState<{ name: string; description: string }[]>([]);

  useEffect(() => {
    if (!visible) {
      setCurrentStep('welcome');
      setPath(null);
      setHiding(false);
    }
  }, [visible]);

  const handleMessage = useCallback((event: MessageEvent) => {
    const { action, data } = event.data;
    if (!action) return;

    switch (action) {
      case 'tutorial:updateStep':
        if (data?.step) {
          setAnimating(true);
          setTimeout(() => {
            setCurrentStep(data.step);
            if (data.path) setPath(data.path);
            setAnimating(false);
          }, 200);
        }
        break;
    }
  }, []);

  useEffect(() => {
    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, [handleMessage]);

  useEffect(() => {
    const handler = (event: MessageEvent) => {
      const { action, data } = event.data;
      if (action === 'tutorial:open' && data?.config) {
        setDiscordLink(data.config.discordLink || '');
        if (data.config.jobs) setJobs(data.config.jobs);
      }
    };
    window.addEventListener('message', handler);
    return () => window.removeEventListener('message', handler);
  }, []);

  const handleAction = useCallback((actionType: string, data?: Record<string, any>) => {
    switch (actionType) {
      case 'skip':
        nuiCallback('tutorial:skip');
        break;
      case 'startTutorial':
        nuiCallback('tutorial:startTutorial');
        break;
      case 'nextStep':
        nuiCallback('tutorial:nextStep', { nextStep: data?.nextStep });
        break;
      case 'choosePath':
        nuiCallback('tutorial:choosePath', { path: data?.path });
        break;
      case 'complete':
        nuiCallback('tutorial:complete');
        break;
    }
  }, []);

  // ============================================================================
  // STEP DEFINITIONS
  // ============================================================================

  const getStepContent = useCallback((): StepContent | null => {
    switch (currentStep) {
      // ==================== WELCOME ====================
      case 'welcome':
        return {
          title: 'Bienvenue !',
          subtitle: 'Votre aventure commence ici',
          icon: <Icon name="auto_awesome" size={28} />,
          progress: 0,
          content: (
            <div className="tutorial-welcome">
              <div className="tutorial-welcome-hero">
                <div className="tutorial-welcome-glow" />
                {serverConfig.serverIcon ? (
                  <img src={serverConfig.serverIcon} alt="" className="tutorial-welcome-logo" />
                ) : (
                  <div className="tutorial-welcome-logo-fallback">
                    <Icon name="auto_awesome" size={32} />
                  </div>
                )}
                <h1>Bienvenue sur {serverConfig.serverName || 'le serveur'} !</h1>
                <p>Nous sommes ravis de vous accueillir parmi nous. Ce guide vous présente en quelques pages l'essentiel du serveur : les bases du RP, le règlement, les fonctionnalités et vos premiers pas en ville.</p>
              </div>

              <div className="tutorial-welcome-divider" />

              <div className="tutorial-welcome-features">
                <div className="tutorial-feature-card">
                  <Icon name="menu_book" size={20} />
                  <span>Apprendre les bases du RP</span>
                </div>
                <div className="tutorial-feature-card">
                  <Icon name="shield" size={20} />
                  <span>Comprendre le règlement</span>
                </div>
                <div className="tutorial-feature-card">
                  <Icon name="sports_esports" size={20} />
                  <span>Connaître les raccourcis</span>
                </div>
                <div className="tutorial-feature-card">
                  <Icon name="work" size={20} />
                  <span>Découvrir les métiers</span>
                </div>
              </div>

              <p className="tutorial-welcome-note">
                <Icon name="warning" size={14} /> Lecture seule : aucune action ne vous sera demandée en jeu. Vous pouvez passer ce guide à tout moment.
              </p>
            </div>
          ),
          actions: [
            { label: 'Commencer', action: 'startTutorial', variant: 'primary' },
          ],
        };

      // ==================== CATEGORIES ====================
      case 'categories':
        return {
          title: 'Programme du guide',
          subtitle: 'Voici ce qui vous attend',
          icon: <Icon name="menu_book" size={28} />,
          progress: 5,
          content: (
            <div className="tutorial-content-section">
              <div className="tutorial-info-block highlight">
                <h3><Icon name="menu_book" size={18} /> Aperçu complet</h3>
                <p>Voici toutes les pages que vous allez parcourir. Il n'y a rien à faire en jeu : lisez, puis cliquez sur « Continuer ».</p>
              </div>
              <div className="tutorial-steps-preview">
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">1</div>
                  <div>
                    <strong>Les bases du RolePlay</strong>
                    <p>Apprenez les fondamentaux du RP et les règles essentielles</p>
                  </div>
                </div>
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">2</div>
                  <div>
                    <strong>Le règlement</strong>
                    <p>Consultez les règles importantes du serveur</p>
                  </div>
                </div>
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">3</div>
                  <div>
                    <strong>Les fonctionnalités</strong>
                    <p>Découvrez les raccourcis et outils à votre disposition</p>
                  </div>
                </div>
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">4</div>
                  <div>
                    <strong>Choisir votre voie</strong>
                    <p>Légale ou illégale — à vous de décider</p>
                  </div>
                </div>
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">5</div>
                  <div>
                    <strong>Vos premiers pas</strong>
                    <p>Permis, véhicule, vêtements et pôle emploi : où aller et comment faire</p>
                  </div>
                </div>
              </div>
            </div>
          ),
          actions: [
            { label: 'C\'est parti !', action: 'nextStep', icon: <Icon name="chevron_right" size={16} />, variant: 'primary', data: { nextStep: 'basics_rp' } },
          ],
        };

      // ==================== BASICS RP ====================
      case 'basics_rp':
        return {
          title: 'Les bases du RolePlay',
          subtitle: 'Ce que vous devez savoir',
          icon: <Icon name="menu_book" size={28} />,
          progress: 15,
          content: (
            <div className="tutorial-content-section">
              <div className="tutorial-info-block">
                <h3><Icon name="group" size={18} /> Qu'est-ce que le RolePlay ?</h3>
                <p>Le RolePlay (RP) consiste à <strong>incarner un personnage fictif</strong> dans un monde virtuel. Vous jouez un rôle, comme un acteur, avec une histoire, des motivations et une personnalité propres.</p>
              </div>
              <div className="tutorial-info-block">
                <h3><Icon name="chat" size={18} /> Communication</h3>
                <p>Utilisez le <strong>micro en jeu</strong> pour parler en tant que votre personnage. Tout ce que vous dites doit être cohérent avec votre rôle. Évitez de parler de choses hors-RP (HRP).</p>
              </div>
              <div className="tutorial-info-block">
                <h3><Icon name="favorite" size={18} /> Respect des autres</h3>
                <p>Chaque joueur incarne un personnage. Respectez les scénarios des autres, ne cassez pas l'immersion, et collaborez pour créer des histoires mémorables.</p>
              </div>
              <div className="tutorial-rules-summary">
                <h3><Icon name="warning" size={18} /> Règles essentielles</h3>
                <ul>
                  <li><strong>Fear RP</strong> — Votre personnage doit avoir peur pour sa vie dans les situations dangereuses</li>
                  <li><strong>No Random DM</strong> — Ne tuez pas sans raison RP valable</li>
                  <li><strong>Metagaming</strong> — N'utilisez pas d'informations obtenues hors-RP</li>
                  <li><strong>Powergaming</strong> — Ne forcez pas des actions irréalistes</li>
                </ul>
              </div>
            </div>
          ),
          actions: [
            { label: 'Continuer', action: 'nextStep', icon: <Icon name="chevron_right" size={16} />, variant: 'primary', data: { nextStep: 'rules_overview' } },
          ],
        };

      // ==================== RULES OVERVIEW ====================
      case 'rules_overview':
        return {
          title: 'Le Règlement',
          subtitle: 'Les règles à respecter',
          icon: <Icon name="shield" size={28} />,
          progress: 30,
          content: (
            <div className="tutorial-content-section">
              <div className="tutorial-info-block highlight">
                <h3><Icon name="shield" size={18} /> Règlement du serveur</h3>
                <p>Le serveur possède un règlement complet que vous pouvez consulter à tout moment avec la commande <code>/reglement</code>. Voici les points les plus importants :</p>
              </div>
              <div className="tutorial-rules-grid">
                <div className="tutorial-rule-card">
                  <div className="tutorial-rule-header">
                    <Icon name="skull" size={18} />
                    <h4>Respect de la vie</h4>
                  </div>
                  <p>Votre personnage tient à sa vie. Agissez en conséquence face aux menaces.</p>
                </div>
                <div className="tutorial-rule-card">
                  <div className="tutorial-rule-header">
                    <Icon name="visibility" size={18} />
                    <h4>Pas de Metagaming</h4>
                  </div>
                  <p>N'utilisez jamais d'informations obtenues en dehors du jeu (stream, Discord, etc.).</p>
                </div>
                <div className="tutorial-rule-card">
                  <div className="tutorial-rule-header">
                    <Icon name="volunteer_activism" size={18} />
                    <h4>Fair-play</h4>
                  </div>
                  <p>Jouez de manière réaliste et respectez les scénarios des autres joueurs.</p>
                </div>
                <div className="tutorial-rule-card">
                  <div className="tutorial-rule-header">
                    <Icon name="chat" size={18} />
                    <h4>Communication</h4>
                  </div>
                  <p>Restez toujours en personnage. Utilisez /report pour les problèmes HRP.</p>
                </div>
                <div className="tutorial-rule-card">
                  <div className="tutorial-rule-header">
                    <Icon name="warning" size={18} />
                    <h4>Interdit de HRP</h4>
                  </div>
                  <p>Ne sortez jamais de votre personnage. Le chat vocal et textuel est exclusivement réservé au jeu.</p>
                </div>
                <div className="tutorial-rule-card">
                  <div className="tutorial-rule-header">
                    <Icon name="directions_car" size={18} />
                    <h4>Conduite réaliste</h4>
                  </div>
                  <p>Adaptez votre conduite à l'environnement. Le Powergaming (sauts irréalistes) est sanctionné.</p>
                </div>
                <div className="tutorial-rule-card">
                  <div className="tutorial-rule-header">
                    <Icon name="shield" size={18} />
                    <h4>Comportement avec les services</h4>
                  </div>
                  <p>Le meurtre de policiers ou de médecins sans scène majeure est interdit.</p>
                </div>
                <div className="tutorial-rule-card">
                  <div className="tutorial-rule-header">
                    <Icon name="flag" size={18} />
                    <h4>Zones de sécurité</h4>
                  </div>
                  <p>Aucun acte criminel n'est toléré dans les zones comme l'hôpital ou le commissariat.</p>
                </div>
              </div>
            </div>
          ),
          actions: [
            { label: 'Continuer', action: 'nextStep', icon: <Icon name="chevron_right" size={16} />, variant: 'primary', data: { nextStep: 'features_overview' } },
          ],
        };

      // ==================== FEATURES OVERVIEW ====================
      case 'features_overview':
        return {
          title: 'Fonctionnalités',
          subtitle: 'Les outils à votre disposition',
          icon: <Icon name="sports_esports" size={28} />,
          progress: 45,
          content: (
            <div className="tutorial-content-section">
              <div className="tutorial-info-block">
                <h3><Icon name="keyboard" size={18} /> Raccourcis essentiels</h3>
              </div>
              <div className="tutorial-keybinds-grid">
                <div className="tutorial-keybind">
                  <KeyCap>F5</KeyCap>
                  <div>
                    <strong>Menu Principal</strong>
                    <span>Gestion véhicule, animations, options</span>
                  </div>
                </div>
                <div className="tutorial-keybind">
                  <KeyCap>Tab</KeyCap>
                  <div>
                    <strong>Inventaire</strong>
                    <span>Gérer vos objets et équipements</span>
                  </div>
                </div>
                <div className="tutorial-keybind">
                  <KeyCap>F2</KeyCap>
                  <div>
                    <strong>Boutique</strong>
                    <span>Acheter des items avec des coins</span>
                  </div>
                </div>
                <div className="tutorial-keybind">
                  <KeyCap>T</KeyCap>
                  <div>
                    <strong>Chat</strong>
                    <span>Commandes et communication textuelle</span>
                  </div>
                </div>
                <div className="tutorial-keybind">
                  <KeyCap>F6</KeyCap>
                  <div>
                    <strong>Menu Job</strong>
                    <span>Actions liées à votre métier</span>
                  </div>
                </div>
                <div className="tutorial-keybind">
                  <KeyCap>Alt</KeyCap>
                  <div>
                    <strong>Interactions</strong>
                    <span>Interagir avec les joueurs et objets proches</span>
                  </div>
                </div>
                <div className="tutorial-keybind">
                  <KeyCap>F7</KeyCap>
                  <div>
                    <strong>Menu Illégal</strong>
                    <span>Actions liées à l'illégalité</span>
                  </div>
                </div>
                <div className="tutorial-keybind">
                  <KeyCap>?</KeyCap>
                  <div>
                    <strong>Personnalisation du HUD</strong>
                    <span>Personnalisez votre interface</span>
                  </div>
                </div>
              </div>
              <div className="tutorial-info-block">
                <h3><Icon name="desktop_windows" size={18} /> Personnalisation du HUD</h3>
                <p>Vous pouvez personnaliser entièrement votre interface via <strong>/hudedit</strong> ou <strong>F5 → Éditeur HUD</strong>. Déplacez, redimensionnez et changez les couleurs de chaque élément.</p>
              </div>
            </div>
          ),
          actions: [
            { label: 'Continuer', action: 'nextStep', icon: <Icon name="chevron_right" size={16} />, variant: 'primary', data: { nextStep: 'choose_path' } },
          ],
        };

      // ==================== CHOOSE PATH ====================
      case 'choose_path':
        return {
          title: 'Votre Voie',
          subtitle: 'Quel chemin souhaitez-vous emprunter ?',
          icon: <Icon name="swords" size={28} />,
          progress: 60,
          content: (
            <div className="tutorial-choice-section">
              <p className="tutorial-choice-intro">
                Ce choix adapte simplement la page suivante du guide.
                <strong> Vous pourrez toujours changer de voie en jeu !</strong>
              </p>
              <div className="tutorial-path-cards">
                <button
                  className="tutorial-path-card legal"
                  onClick={() => handleAction('choosePath', { path: 'legal' })}
                >
                  <div className="tutorial-path-card-icon">
                    <Icon name="balance" size={36} />
                  </div>
                  <h3>Voie Légale</h3>
                  <p>Devenez un citoyen modèle. Exercez un métier, montez votre entreprise, et contribuez à la société.</p>
                  <div className="tutorial-path-tags">
                    <span><Icon name="work" size={12} /> Métiers</span>
                    <span><Icon name="group" size={12} /> Communauté</span>
                  </div>
                  <div className="tutorial-path-arrow"><Icon name="arrow_forward" size={20} /></div>
                </button>
                <button
                  className="tutorial-path-card illegal"
                  onClick={() => handleAction('choosePath', { path: 'illegal' })}
                >
                  <div className="tutorial-path-card-icon">
                    <Icon name="skull" size={36} />
                  </div>
                  <h3>Voie Illégale</h3>
                  <p>Fondez votre organisation criminelle. Contrôlez des territoires, gérez vos membres et dominez la ville.</p>
                  <div className="tutorial-path-tags">
                    <span><Icon name="workspace_premium" size={12} /> Organisation</span>
                    <span><Icon name="target" size={12} /> Missions</span>
                    <span><Icon name="map" size={12} /> Territoires</span>
                  </div>
                  <div className="tutorial-path-arrow"><Icon name="arrow_forward" size={20} /></div>
                </button>
              </div>
            </div>
          ),
        };

      // ==================== PATH CHOSEN ====================
      case 'path_chosen':
        if (path === 'illegal') {
          return {
            title: 'La Voie Illégale',
            subtitle: 'Le monde du crime',
            icon: <Icon name="skull" size={28} />,
            progress: 75,
            content: (
              <div className="tutorial-content-section">
                <div className="tutorial-info-block highlight">
                  <h3><Icon name="workspace_premium" size={18} /> La Tablette Illégale (F7)</h3>
                  <p>Votre outil principal sera la <strong>tablette illégale</strong>, accessible avec <KeyCap>F7</KeyCap>. Elle vous permet de gérer votre organisation criminelle.</p>
                </div>
                <div className="tutorial-illegal-features">
                  <div className="tutorial-illegal-feature">
                    <Icon name="target" size={18} />
                    <div>
                      <strong>Missions</strong>
                      <p>Complétez des missions quotidiennes et hebdomadaires pour gagner de l'XP et monter en niveau.</p>
                    </div>
                  </div>
                  <div className="tutorial-illegal-feature">
                    <Icon name="map" size={18} />
                    <div>
                      <strong>Territoires</strong>
                      <p>Contrôlez des zones de la ville pour étendre votre influence et débloquer des avantages.</p>
                    </div>
                  </div>
                  <div className="tutorial-illegal-feature">
                    <Icon name="group" size={18} />
                    <div>
                      <strong>Membres et Rangs</strong>
                      <p>Recrutez des membres, créez des rangs avec des permissions personnalisées.</p>
                    </div>
                  </div>
                  <div className="tutorial-illegal-feature">
                    <Icon name="bolt" size={18} />
                    <div>
                      <strong>Progression</strong>
                      <p>Votre gang évolue : Petite frappe → Gang de Rue → Réseau Mafieux → Empire Criminel.</p>
                    </div>
                  </div>
                  <div className="tutorial-illegal-feature">
                    <Icon name="smartphone" size={18} />
                    <div>
                      <strong>CrimeNet</strong>
                      <p>Accédez à l'application CrimeNet depuis votre téléphone pour consulter le marché noir et passer des contrats anonymes.</p>
                    </div>
                  </div>
                </div>
                <p className="tutorial-tip"><Icon name="skull" size={14} /> Vous pourrez créer votre organisation via la tablette F7 dès la fin de ce guide.</p>
              </div>
            ),
            actions: [
              { label: 'Continuer', action: 'nextStep', icon: <Icon name="chevron_right" size={16} />, variant: 'primary', data: { nextStep: 'first_steps' } },
            ],
          };
        }
        return {
          title: 'La Voie Légale',
          subtitle: 'Découvrez les opportunités',
          icon: <Icon name="balance" size={28} />,
          progress: 75,
          content: (
            <div className="tutorial-content-section">
              <div className="tutorial-info-block highlight">
                <h3><Icon name="work" size={18} /> Les métiers</h3>
                <p>Le serveur propose de nombreux métiers légaux : <strong>policier, médecin, mécanicien, taxi, livreur, fermier</strong> et bien d'autres. Chaque métier a ses propres mécaniques et interactions.</p>
              </div>
              <div className="tutorial-info-block">
                <h3><Icon name="star" size={18} /> Créer votre propre métier</h3>
                <p>Vous avez une idée de métier unique ? Vous pouvez <strong>créer un ticket sur le Discord</strong> pour proposer un nouveau métier. L'équipe étudie chaque proposition !</p>
                {discordLink && (
                  <p className="tutorial-discord-link">
                    <Icon name="chat" size={14} /> Discord : <code>{discordLink}</code>
                  </p>
                )}
              </div>
              <div className="tutorial-info-block">
                <h3><Icon name="trophy" size={18} /> Progression</h3>
                <p>Gagnez de l'argent, achetez des propriétés, des véhicules, et construisez votre réputation dans la ville. Les possibilités sont infinies !</p>
              </div>
            </div>
          ),
          actions: [
            { label: 'Continuer', action: 'nextStep', icon: <Icon name="chevron_right" size={16} />, variant: 'primary', data: { nextStep: 'first_steps' } },
          ],
        };

      // ==================== FIRST STEPS (informatif) ====================
      case 'first_steps':
        return {
          title: 'Vos premiers pas',
          subtitle: 'À faire une fois en ville, à votre rythme',
          icon: <Icon name="rocket_launch" size={28} />,
          progress: 90,
          content: (
            <div className="tutorial-content-section">
              <div className="tutorial-info-block highlight">
                <h3><Icon name="rocket_launch" size={18} /> À vous de jouer</h3>
                <p>Rien n'est obligatoire et rien n'est chronométré. Voici simplement l'ordre conseillé pour bien démarrer votre vie en ville.</p>
              </div>

              <div className="tutorial-steps-preview">
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">1</div>
                  <div>
                    <strong>Passez votre permis de conduire</strong>
                    <p>Rendez-vous à l'auto-école indiquée sur la carte. Vous y passerez un examen théorique puis pratique. Le permis est obligatoire pour conduire légalement.</p>
                  </div>
                </div>
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">2</div>
                  <div>
                    <strong>Procurez-vous un véhicule</strong>
                    <p>Passez chez un concessionnaire pour acheter votre premier véhicule. Il sera automatiquement enregistré dans votre garage.</p>
                  </div>
                </div>
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">3</div>
                  <div>
                    <strong>Personnalisez votre tenue</strong>
                    <p>Rendez-vous dans un magasin de vêtements pour habiller votre personnage comme vous l'entendez.</p>
                  </div>
                </div>
                <div className="tutorial-step-preview-item">
                  <div className="tutorial-step-number">4</div>
                  <div>
                    <strong>Trouvez un métier au pôle emploi</strong>
                    <p>Parlez à la personne au comptoir du pôle emploi pour choisir un métier. Vous pourrez en changer à tout moment.</p>
                  </div>
                </div>
              </div>

              {jobs.length > 0 && (
                <>
                  <div className="tutorial-info-block">
                    <h3><Icon name="work" size={18} /> Métiers accessibles sans expérience</h3>
                    <p>Idéals pour vos premiers billets, disponibles immédiatement au pôle emploi :</p>
                  </div>
                  <div className="tutorial-jobs-list">
                    {jobs.map((job, i) => (
                      <div key={i} className="tutorial-job-card">
                        <div className="tutorial-job-header">
                          <Icon name="work" size={16} />
                          <strong>{job.name}</strong>
                        </div>
                        <p>{job.description}</p>
                      </div>
                    ))}
                  </div>
                </>
              )}

              <p className="tutorial-tip"><Icon name="star" size={14} /> Perdu ? Ouvrez la carte : les points d'intérêt (auto-école, concessionnaire, magasins, pôle emploi) y sont indiqués.</p>
            </div>
          ),
          actions: [
            { label: 'Continuer', action: 'nextStep', icon: <Icon name="chevron_right" size={16} />, variant: 'primary', data: { nextStep: 'tutorial_complete' } },
          ],
        };

      // ==================== TUTORIAL COMPLETE ====================
      case 'tutorial_complete':
        return {
          title: 'Félicitations !',
          subtitle: 'Vous êtes prêt',
          icon: <Icon name="trophy" size={28} />,
          progress: 100,
          content: (
            <div className="tutorial-complete-page">
              <div className="tutorial-complete-hero">
                <div className="tutorial-complete-trophy-ring">
                  <div className="tutorial-complete-trophy-glow" />
                  <Icon name="trophy" size={48} />
                </div>
                <h1>Guide terminé !</h1>
                <p>Vous avez lu toutes les pages. Votre aventure sur <strong>{serverConfig.serverName || 'le serveur'}</strong> commence maintenant.</p>
              </div>

              <div className="tutorial-complete-achievements">
                <div className="tutorial-complete-achievement">
                  <div className="tutorial-complete-achievement-icon">
                    <Icon name="menu_book" size={18} />
                  </div>
                  <div className="tutorial-complete-achievement-info">
                    <strong>Bases du RP</strong>
                    <span>Lues</span>
                  </div>
                  <Icon name="check_circle" size={16} className="tutorial-complete-check" />
                </div>
                <div className="tutorial-complete-achievement">
                  <div className="tutorial-complete-achievement-icon">
                    <Icon name="shield" size={18} />
                  </div>
                  <div className="tutorial-complete-achievement-info">
                    <strong>Règlement</strong>
                    <span>Consulté</span>
                  </div>
                  <Icon name="check_circle" size={16} className="tutorial-complete-check" />
                </div>
                <div className="tutorial-complete-achievement">
                  <div className="tutorial-complete-achievement-icon">
                    <Icon name="sports_esports" size={18} />
                  </div>
                  <div className="tutorial-complete-achievement-info">
                    <strong>Raccourcis</strong>
                    <span>Découverts</span>
                  </div>
                  <Icon name="check_circle" size={16} className="tutorial-complete-check" />
                </div>
                <div className="tutorial-complete-achievement">
                  <div className="tutorial-complete-achievement-icon">
                    <Icon name="swords" size={18} />
                  </div>
                  <div className="tutorial-complete-achievement-info">
                    <strong>Votre voie</strong>
                    <span>{path === 'illegal' ? 'Illégale' : 'Légale'}</span>
                  </div>
                  <Icon name="check_circle" size={16} className="tutorial-complete-check" />
                </div>
                <div className="tutorial-complete-achievement">
                  <div className="tutorial-complete-achievement-icon">
                    <Icon name="directions_car" size={18} />
                  </div>
                  <div className="tutorial-complete-achievement-info">
                    <strong>Permis et véhicule</strong>
                    <span>Marche à suivre connue</span>
                  </div>
                  <Icon name="check_circle" size={16} className="tutorial-complete-check" />
                </div>
                <div className="tutorial-complete-achievement">
                  <div className="tutorial-complete-achievement-icon">
                    <Icon name="work" size={18} />
                  </div>
                  <div className="tutorial-complete-achievement-info">
                    <strong>Pôle emploi</strong>
                    <span>Présenté</span>
                  </div>
                  <Icon name="check_circle" size={16} className="tutorial-complete-check" />
                </div>
              </div>

              <div className="tutorial-complete-nextsteps">
                <h3><Icon name="auto_awesome" size={16} /> Et maintenant ?</h3>
                <div className="tutorial-complete-nextsteps-grid">
                  {path === 'illegal' ? (
                    <>
                      <div className="tutorial-complete-nextstep-card">
                        <Icon name="skull" size={20} />
                        <div>
                          <strong>Tablette F7</strong>
                          <p>Créez votre organisation criminelle</p>
                        </div>
                      </div>
                      <div className="tutorial-complete-nextstep-card">
                        <Icon name="target" size={20} />
                        <div>
                          <strong>Missions</strong>
                          <p>Complétez des missions pour monter en niveau</p>
                        </div>
                      </div>
                    </>
                  ) : (
                    <>
                      <div className="tutorial-complete-nextstep-card">
                        <Icon name="work" size={20} />
                        <div>
                          <strong>Métiers</strong>
                          <p>Explorez les différents métiers disponibles</p>
                        </div>
                      </div>
                      <div className="tutorial-complete-nextstep-card">
                        <Icon name="star" size={20} />
                        <div>
                          <strong>Progression</strong>
                          <p>Gagnez de l'argent et montez en grade</p>
                        </div>
                      </div>
                    </>
                  )}
                  <div className="tutorial-complete-nextstep-card">
                    <Icon name="build" size={20} />
                    <div>
                      <strong>Mécano</strong>
                      <p>Personnalisez votre véhicule (<KeyCap>F5</KeyCap> → Status entreprises)</p>
                    </div>
                  </div>
                  <div className="tutorial-complete-nextstep-card">
                    <Icon name="chat" size={20} />
                    <div>
                      <strong>Communauté</strong>
                      <p>N'hésitez pas à demander de l'aide au staff</p>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          ),
          actions: [
            { label: 'Commencer l\'aventure !', action: 'complete', icon: <Icon name="rocket_launch" size={16} />, variant: 'primary' },
          ],
        };

      default:
        return null;
    }
  }, [currentStep, path, discordLink, jobs, handleAction, primaryColor, serverConfig]);

  const stepContent = getStepContent();

  // ============================================================================
  // PROGRESS STEPS FOR SIDEBAR
  // ============================================================================

  const progressSteps = useMemo(() => {
    const base = [
      { id: 'welcome', label: 'Bienvenue', icon: <Icon name="auto_awesome" size={16} /> },
      { id: 'categories', label: 'Programme', icon: <Icon name="menu_book" size={16} /> },
      { id: 'basics_rp', label: 'Bases du RP', icon: <Icon name="menu_book" size={16} /> },
      { id: 'rules_overview', label: 'Règlement', icon: <Icon name="shield" size={16} /> },
      { id: 'features_overview', label: 'Fonctionnalités', icon: <Icon name="sports_esports" size={16} /> },
      { id: 'choose_path', label: 'Votre voie', icon: <Icon name="swords" size={16} /> },
    ];

    if (path === 'legal') {
      base.push({ id: 'path_chosen', label: 'Voie Légale', icon: <Icon name="balance" size={16} /> });
    } else if (path === 'illegal') {
      base.push({ id: 'path_chosen', label: 'Voie Illégale', icon: <Icon name="skull" size={16} /> });
    }

    base.push(
      { id: 'first_steps', label: 'Premiers pas', icon: <Icon name="rocket_launch" size={16} /> },
      { id: 'tutorial_complete', label: 'Terminé', icon: <Icon name="trophy" size={16} /> },
    );

    return base;
  }, [path]);

  const getStepStatus = useCallback((stepId: string): 'completed' | 'active' | 'pending' => {
    const currentIndex = progressSteps.findIndex(s => s.id === currentStep);
    const thisIndex = progressSteps.findIndex(s => s.id === stepId);

    if (currentIndex === -1) return 'pending';
    if (thisIndex < currentIndex) return 'completed';
    if (thisIndex === currentIndex) return 'active';
    return 'pending';
  }, [currentStep, progressSteps]);

  if (!visible) return null;

  return (
    <div className={`tutorial-overlay ${hiding ? 'tutorial-hiding' : ''} ${animating ? 'tutorial-animating' : ''}`}>
      <div className="tutorial-container" style={{ ...tutorialAccentVars, '--vt-accent': primaryColor } as React.CSSProperties}>
        {/* Sidebar */}
        <div className="tutorial-sidebar">
          <div className="tutorial-sidebar-header">
            {serverConfig.serverIcon && (
              <img src={serverConfig.serverIcon} alt="" className="tutorial-sidebar-logo" />
            )}
            <div className="tutorial-sidebar-title">
              <h1>{serverConfig.serverName || 'Voltre'}</h1>
              <p>Tutoriel</p>
            </div>
          </div>

          {/* Progress bar */}
          <div className="tutorial-sidebar-progress">
            <div className="tutorial-sidebar-progress-bar">
              <div
                className="tutorial-sidebar-progress-fill"
                style={{ width: `${stepContent?.progress || 0}%` }}
              />
            </div>
            <span className="tutorial-sidebar-progress-text">{stepContent?.progress || 0}%</span>
          </div>

          {/* Steps */}
          <nav className="tutorial-sidebar-nav">
            {progressSteps.map((step) => {
              const status = getStepStatus(step.id);
              return (
                <div
                  key={step.id}
                  className={`tutorial-sidebar-step ${status}`}
                >
                  {status === 'active' && <div className="tutorial-sidebar-indicator" />}
                  <div className="tutorial-sidebar-step-icon">
                    {status === 'completed' ? <Icon name="check_circle" size={16} /> : step.icon}
                  </div>
                  <span>{step.label}</span>
                  <Icon name="chevron_right" size={14} className="tutorial-sidebar-arrow" />
                </div>
              );
            })}
          </nav>

          <div className="tutorial-sidebar-footer">
            <button className="tutorial-skip-btn" onClick={() => handleAction('skip')}>
              <Icon name="close" size={16} />
              <span>Passer le tutoriel</span>
            </button>
          </div>
        </div>

        {/* Content */}
        <div className="tutorial-content">
          {stepContent && (
            <>
              <div className="tutorial-content-header">
                <div className="tutorial-content-header-text">
                  {stepContent.subtitle && <span className="tutorial-content-subtitle">{stepContent.subtitle}</span>}
                  <h2>{stepContent.title}</h2>
                </div>
              </div>

              <div className="tutorial-content-body">
                {stepContent.content}
              </div>

              {stepContent.actions && stepContent.actions.length > 0 && (
                <div className="tutorial-content-actions">
                  {stepContent.actions.map((action, i) => (
                    <button
                      key={i}
                      className={`tutorial-action-btn ${action.variant || 'primary'}`}
                      onClick={() => handleAction(action.action, action.data)}
                    >
                      {action.icon}
                      <span>{action.label}</span>
                    </button>
                  ))}
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
};

export default Tutorial;
