# Trading101 Lesson Engine

Un moteur de leçons interactif style Duolingo pour SwiftUI, entièrement piloté par JSON.

## Architecture

```
LessonEngine/
├── Models/
│   ├── LessonModels.swift      # Modèles de données (Lesson, Block, Exercise)
│   └── UserProgress.swift       # Progression utilisateur
├── Engine/
│   ├── LessonEngine.swift       # Gestion d'état et logique
│   └── LessonLoader.swift       # Chargement JSON + stockage
├── Components/
│   ├── DesignSystem.swift       # Couleurs, fonts, spacing
│   ├── Buttons.swift            # Boutons réutilisables
│   ├── Cards.swift              # Cartes (teaching, feedback)
│   ├── ProgressBar.swift        # Barre de progression + XP
│   └── Animations.swift         # Animations (shake, bounce, confetti)
├── Views/
│   ├── LessonPlayerView.swift   # Vue principale du player
│   └── Exercises/
│       ├── ExerciseRenderer.swift      # Router d'exercices
│       ├── MultipleChoiceView.swift    # QCM
│       ├── TrueFalseView.swift         # Vrai/Faux
│       ├── DragAndDropView.swift       # Glisser-déposer
│       ├── MatchPairsView.swift        # Associer paires
│       ├── FillBlankView.swift         # Texte à trous
│       ├── OrderStepsView.swift        # Ordonner étapes
│       ├── ScenarioDecisionView.swift  # Décision scénario
│       ├── MiniCalculationView.swift   # Calculs simples
│       ├── PortfolioBuildingView.swift # Construction portfolio
│       ├── FlashcardView.swift         # Cartes mémoire
│       ├── ImageQuestionView.swift     # Questions images
│       └── IdentifyMistakesView.swift  # Identifier erreurs
└── LessonEngineDemo.swift       # App de démonstration
```

## Types d'exercices supportés

| Type | Description |
|------|-------------|
| `multiple_choice` | Question à choix multiples |
| `true_false` | Vrai ou Faux |
| `drag_and_drop` | Classer des éléments dans des catégories |
| `match_pairs` | Associer des paires |
| `fill_blank` | Compléter les espaces vides |
| `order_steps` | Remettre des étapes dans l'ordre |
| `scenario_decision` | Prendre une décision basée sur un scénario |
| `mini_calculation` | Effectuer un calcul simple |
| `portfolio_building` | Construire un portefeuille d'investissement |
| `flashcards` | Révision avec cartes recto-verso |
| `image_question` | Question basée sur une image |
| `tap_correct_graph` | Sélectionner le bon graphique |
| `identify_mistakes` | Identifier les erreurs dans une liste |

## Utilisation

### 1. Charger une leçon depuis JSON

```swift
let engine = LessonEngine()

// Charger depuis un fichier bundle
Task {
    try await engine.loadLessonFromJSON(
        named: "Chapter1_Content",
        lessonId: "lesson_1_1"
    )
}

// Ou charger directement un objet LessonData
engine.loadLesson(lessonData)
```

### 2. Afficher le player

```swift
LessonPlayerView(
    lesson: myLesson,
    onClose: {
        // L'utilisateur ferme la leçon
    },
    onComplete: { completedLesson, xpEarned in
        // Leçon terminée !
    }
)
```

### 3. Structure JSON d'une leçon

```json
{
  "id": "lesson_1_1",
  "title": "Qu'est-ce qu'un investissement ?",
  "xpReward": 30,
  "estimatedDuration": "8-10 minutes",
  "badgeUnlocked": null,
  "prerequisites": [],
  "blocks": [
    {
      "id": "block_1",
      "type": "teaching",
      "content": {
        "title": "Dépenser vs Investir",
        "text": "Quand tu achètes un café..."
      }
    },
    {
      "id": "block_2",
      "type": "exercise",
      "exerciseType": "multiple_choice",
      "xp": 5,
      "content": {
        "question": "Est-ce un investissement ?",
        "options": [
          {"id": "a", "text": "Oui"},
          {"id": "b", "text": "Non"}
        ],
        "correctAnswer": "b",
        "explanation": "Explication..."
      }
    }
  ],
  "completion": {
    "message": "Bravo !",
    "xpEarned": 30,
    "nextLesson": "lesson_1_2"
  }
}
```

## Fonctionnalités

### Animations
- ✅ Transition fluide entre les blocs
- ✅ Animation shake pour mauvaise réponse
- ✅ Animation bounce pour boutons
- ✅ Confetti à la fin de leçon
- ✅ Animation XP counter
- ✅ Badge unlock overlay avec glow

### Feedback
- ✅ Feedback instantané après chaque réponse
- ✅ Explication détaillée
- ✅ Bonne réponse mise en évidence
- ✅ XP gagné affiché

### Progression
- ✅ Barre de progression en temps réel
- ✅ Compteur XP animé
- ✅ Sauvegarde de la progression
- ✅ Système de prérequis entre leçons

### Complétion
- ✅ Écran de fin avec statistiques
- ✅ Précision affichée
- ✅ Badge débloqué
- ✅ Animation de célébration

## Design System

### Couleurs
```swift
Color.trading101.primary      // Vert Duolingo
Color.trading101.secondary    // Bleu
Color.trading101.accent       // Orange
Color.trading101.success      // Vert succès
Color.trading101.error        // Rouge erreur
Color.trading101.xpGold       // Or XP
Color.trading101.background   // Fond sombre
Color.trading101.cardBackground // Cartes
```

### Typographie
```swift
Font.trading101Title()      // Titres
Font.trading101Headline()   // Sous-titres
Font.trading101Body()       // Corps de texte
Font.trading101BodyBold()   // Corps gras
Font.trading101Caption()    // Petits textes
Font.trading101XP()         // Compteurs XP
```

## Ajouter un nouveau type d'exercice

1. Créer la vue dans `Views/Exercises/`
2. Ajouter le type dans `ExerciseType` enum
3. Ajouter le cas dans `ExerciseRenderer.swift`
4. Ajouter la méthode de validation dans `LessonEngine.swift`

## Intégration avec le contenu JSON

Le moteur charge automatiquement n'importe quel fichier JSON respectant le schéma `ChapterData`. Ajouter une nouvelle leçon ne nécessite aucune modification du code Swift.

```swift
// Le fichier Chapter1_Content.json contient toutes les leçons du chapitre 1
// Le moteur les charge et les affiche automatiquement
```

## Prochaines étapes

- [ ] Intégrer la carte de cours (course map)
- [ ] Ajouter le système de streaks
- [ ] Ajouter les achievements
- [ ] Synchronisation cloud de la progression
- [ ] Mode hors-ligne
