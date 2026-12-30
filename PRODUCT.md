# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Students preparing for the NEET entrance examination.

## Product Purpose

NEET Mitos is a free, offline-first NEET preparation app. It helps students identify a useful next study action and make measurable progress in a focused session.

## Positioning

The app supports a study loop of deciding what to do, studying, practicing, learning from mistakes, and returning to review.

## Operating Context

Students use the app for learning and revision with study materials, question practice, tests, flashcards, and spaced repetition. The repository documents Android and web as product targets and includes Flutter Android, iOS, and web targets. The current release is a controlled local beta: study is offline-first and stored locally, cloud sync and the remote AI proxy are disabled by default, and any AI-assisted feature requires an explicitly configured backend that the user has reviewed and enabled.

## Capabilities and Constraints

The existing flashcard creation flow accepts a text-based PDF (up to 10 MB, with optional page range) or pasted notes. Users choose a subject, deck name, card density (10, 20, or 30), and card language (English or Hinglish). AI-generated cards are previewed for review/removal before they are saved locally and opened for study. Scanned image-only PDFs are not supported by this flow. Generation requires an available Gemini backend/API key; selected source text is sent to that configured backend. AI-generated content should be reviewed before use. The requested redesign is scoped to the existing flashcard setup/generation screen; dashboard, study screen, and feature behavior remain unchanged.

## Brand Commitments

The product is named NEET Mitos. The supplied app icon's navy-and-teal loop remains the recognizable identity mark. The existing Fresh Focus design system uses a pale-mint canvas, white surfaces, readable charcoal text, and restrained emerald primary actions.

## Evidence on Hand

The Flutter app source, product/design documentation, existing flashcard generation service and screen, shared theme tokens, and the user's supplied flashcard-creation reference image are available in the repository/session. Do not imply unsupported image uploads, DOCX support, AI-usage estimates, or deferred generation.

## Product Principles

- Keep a useful next study action clear.
- Preserve offline-ready study and local flashcard storage where supported.
- Ground generated learning content in the chosen source and let users review it.
- Communicate AI availability and limitations honestly.
