# Product Requirements Document: Grocery Planner App

## 1. Introduction

*   **1.1. Problem Statement:** Many households struggle with inefficient grocery planning, leading to forgotten items, impulse buys, and budget overruns. Existing solutions are often too simple, lacking features for detailed tracking, or too complex for quick, everyday use.
*   **1.2. Vision:** To create a comprehensive, user-friendly mobile application that streamlines the entire grocery planning process, from list creation and budgeting to purchase tracking and recipe discovery.
*   **1.3. Target Audience:** Tech-savvy grocery shoppers (18+) who want to optimize their shopping trips, manage their budgets effectively, and reduce food waste. This includes busy professionals, families, and budget-conscious students.

## 2. Goals and Objectives

*   **2.1. Business Goals:**
    *   Develop a high-quality, feature-rich application that can be extended with premium features in the future.
    *   Build a maintainable and scalable codebase by adhering to Clean Architecture principles.
    *   Foster a community of users who can contribute to a shared catalog of grocery items and recipes.
*   **2.2. User Goals:**
    *   Quickly create and manage detailed shopping lists.
    *   Track spending and stay within a set budget.
    *   Plan shopping trips in advance to save time.
    *   Gain insights into purchasing habits through reports.
    *   Discover and save recipes based on available ingredients.

## 3. User Personas

*   **3.1. The Busy Professional (Priya):**
    *   **Bio:** A 32-year-old software developer with a demanding schedule.
    *   **Needs:** Efficiency and organization. Wants to plan her weekly groceries quickly, avoid multiple trips to the store, and track her spending without much effort.
    *   **Pain Points:** Often forgets items, makes impulse buys, and doesn't have time to compare prices.
*   **3.2. The Budget-Conscious Student (Alex):**
    *   **Bio:** A 21-year-old university student living with roommates.
    *   **Needs:** A simple way to manage a tight budget, split costs with others, and find affordable meal ideas.
    *   **Pain Points:** Struggles to keep track of grocery expenses, finds it hard to plan meals that are both cheap and healthy, and needs to coordinate shopping with roommates.

## 4. Features and Requirements

### 4.1. Sprint 1 & Sprint 2: Core & Planning Features (Complete)

*   **Sprint 1 (`v1.0.0`):** Purchase List Management, Catalog Management, Category Management, and Settings foundation.
*   **Sprint 2 (`v1.1.0`):** Shopping Schedule (local reminders & device calendar export), Reports & Analytics (weekly/monthly spending & category breakdown via `fl_chart`), `AppDatabase` v2 migration, and AppBar Settings navigation.

#### 4.1.1. Purchase List Management
*   **User Story:** As a user, I want to create a new shopping list so that I can organize my upcoming purchases.
*   **Acceptance Criteria:**
    *   The user can create a list with a name, budget, and optional notes.
    *   The user can add items to the list, specifying quantity, unit price, and category.
    *   The user can mark items as "purchased" and see a running total of their expenses.
    *   The user can view lists in "To Buy" and "Purchased" tabs.

#### 4.1.2. Catalog & Category Management
*   **User Story:** As a user, I want a searchable catalog organized by custom categories in one place so that I can quickly manage items and add them to my lists.
*   **Acceptance Criteria:**
    *   The app provides a pre-populated list of common grocery items and default categories.
    *   The user can manage both catalog items (`Items` tab) and categories (`Categories` tab) inside the unified Catalog screen.
    *   The user can search the catalog by item name and filter by category chips.
    *   When adding from the catalog, the item's name and category are pre-filled.

### 4.2. Product Roadmap (Sprints 3–6)

> See [ROADMAP.md](ROADMAP.md) and [SPRINT_3_PLAN.md](SPRINT_3_PLAN.md) for the complete sprint-by-sprint breakdown, ProKit/Tocly UI kit mappings, and linked GitHub issues.

#### 4.2.1. Sprint 3 (`v1.2.0`) — Hybrid Material 3 UI Overhaul, Catalog+Category Merge & Core Polish
*   Adopt a Hybrid Material 3 Design System (ProKit + Tocly visual patterns, bundled `Poppins` typography, Light & Dark parity).
*   Consolidate `Category` inside `Catalog` (`Items | Categories` segmented tabs + category filter chips) for a cleaner 4-tab bottom bar (`Lists`, `Catalog`, `Schedule`, `Reports`).
*   Complete Settings (reactive Light/Dark/System theme switcher, functional notification toggle, BDT `৳` currency), delete list cascade fix (`#15`), starter catalog seeding & search (`#27`), item price-fluctuation line chart (`#25`), calendar grid/recurring trips (`#26`), and core unit/BLoC tests (`#16`).

#### 4.2.2. Sprint 4 (`v1.3.0`) — Recipes & Meal Planning
*   Upgrade `AppDatabase` to v3 with rich `Recipe` metadata and `MealPlanEntry`.
*   Add `Recipes` as the 5th bottom navigation tab with multi-step recipe composer, dynamic servings scaler, step-by-step cooking mode, favorites/collections, weekly meal planner, and one-tap "Add Ingredients to Shopping List".

#### 4.2.3. Sprint 5 (`v1.4.0`) — Localization (EN/BN), Barcode Quick-Add & Export/Backup
*   Full English & Bengali localization (`flutter_localizations` + ARB) with reactive Settings language switcher.
*   Camera barcode scanner (`mobile_scanner`) matching local `CatalogItemModel.barcode` with OpenFoodFacts fallback.
*   Export/share lists as formatted text or PDF, plus full local JSON/SQLite backup & restore in Settings.

#### 4.2.4. Sprint 6 (`v2.0.0`) — AI Smart Assistant, Cloud Sync & Real-Time Family Sharing
*   Offline smart heuristics (restock cadence, budget & price insights) paired with Gemini / Firebase AI Logic (optional BYOK key in Settings) for natural-language list generation, budget optimization, and pantry-to-recipe ideas.
*   Optional authentication (Google, Apple, Email) keeping offline-first usage intact, encrypted cross-device cloud sync (`AppDatabase` v4), and real-time shared household shopping lists.

## 5. User Flow and Design Principles

*   **5.1. Core User Flows:**
    *   **Creating a new list:** `Home Screen -> FAB (+) -> Editor Page -> Fill Details -> Save`
    *   **Adding an item:** `List Details Page -> Add Item -> Select from Catalog/Enter Custom -> Save`
*   **5.2. Design Principles:**
    *   **Simplicity:** The UI should be clean, intuitive, and easy to navigate.
    *   **Offline-First:** All core features must be available without an internet connection.
    *   **Efficiency:** Minimize the number of taps required to perform common actions.

## 6. Success Metrics

*   **6.1. Key Performance Indicators (KPIs):**
    *   **User Engagement:** Daily Active Users (DAU) and Monthly Active Users (MAU).
    *   **Feature Adoption:** Number of lists created, items added, and reports viewed.
    *   **User Retention:** Percentage of users who return to the app after 1, 7, and 30 days.
    *   **App Performance:** Crash-free rate and average list load time.

## 7. Assumptions and Constraints

*   **7.1. Assumptions:**
    *   Users have a basic understanding of how to use mobile applications.
    *   Users have access to a smartphone with iOS 14+ or Android 9+.
*   **7.2. Constraints:**
    *   The initial version will only support English and Bengali.
    *   The app will be developed as a stand-alone mobile application, with backend services to be added in the future.