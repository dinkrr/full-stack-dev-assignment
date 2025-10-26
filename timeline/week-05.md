# Week 5 — Frontend Development I (Nov 29-Dec 5, 2025)

**Focus:** Scaffold the React application, implement global layout, apply Twitter-inspired styling, and complete Reviews feature UI with CRUD.

---

## Day 29 • Nov 29, Friday • 2 hours
- **Tasks:** Create React app (`create-react-app` or Vite); organise folder structure; install dependencies (`axios`, `react-router-dom`); set proxy to backend.
- **Learning:** `05_FRONTEND/01_SETUP.md`, [CRA Docs](https://create-react-app.dev/).
- **Deliverables:** Running React dev server; project folders (components/pages/services); proxy configuration verified.
- **Time Split:** 60 min setup, 60 min configuration.

## Day 30 • Nov 30, Saturday • 3 hours
- **Tasks:** Build reusable layout components (Sidebar, MainContent); wire up router with base routes; ensure navigation flow.
- **Learning:** `05_FRONTEND/02_LAYOUT.md`, [React Router Tutorial](https://reactrouter.com/en/main/start/tutorial).
- **Deliverables:** Layout renders Reviews/Complaints/Profile shells; navigation links functional; route placeholders committed.
- **Time Split:** 120 min component building, 60 min testing.

## Day 31 • Dec 1, Sunday • 3 hours
- **Tasks:** Implement global styling (dark theme, Twitter feel); establish utility classes; ensure responsive layout.
- **Learning:** `05_FRONTEND/03_STYLING.md`, [Flexbox Guide](https://css-tricks.com/snippets/css/a-guide-to-flexbox/).
- **Deliverables:** `index.css` or equivalent styling file; dark theme applied; responsiveness checked across screen sizes.
- **Time Split:** 150 min CSS work, 30 min responsive testing.

## Day 32 • Dec 2, Monday • 2 hours
- **Tasks:** Set up Axios instance; implement API helper methods for Reviews/Complaints/Profile; encapsulate error handling.
- **Learning:** `05_FRONTEND/04_API_SERVICE.md`, [Axios Intro](https://axios-http.com/docs/intro).
- **Deliverables:** `services/api.js` (or similar) exporting typed functions; axios interceptors configured (optional).
- **Time Split:** 90 min coding, 30 min verification.

## Day 33 • Dec 3, Tuesday • 2 hours
- **Tasks:** Build Reviews page UI; fetch and display review list; handle loading/error UI; connect to backend data.
- **Learning:** `05_FRONTEND/05_REVIEWS_PAGE.md`, [Thinking in React](https://react.dev/learn/thinking-in-react).
- **Deliverables:** Reviews list renders real data; skeleton/loading states shown; errors surfaced gracefully.
- **Time Split:** 90 min implementation, 30 min testing.

## Day 34 • Dec 4, Wednesday • 2 hours
- **Tasks:** Implement review compose form; apply client-side validation; handle submission; refresh list on success.
- **Learning:** `05_FRONTEND/06_REVIEW_FORM.md`, [React Forms](https://react.dev/reference/react-dom/components/form).
- **Deliverables:** Form with validation messages; POST request success path; UI updates without full reload.
- **Time Split:** 60 min form coding, 60 min validation/testing.

## Day 35 • Dec 5, Thursday • 2 hours
- **Tasks:** Add delete (and optional edit) functionality; provide confirmation prompts; retest full CRUD flow.
- **Learning:** `05_FRONTEND/07_REVIEW_CRUD.md`.
- **Deliverables:** Delete icon/button functional; optional edit mode; Toasts/alerts for success/failure.
- **Time Split:** 90 min implementation, 30 min regression testing.

---

**End-of-Week Checklist**
- [ ] Frontend project structure stable and committed.
- [ ] Layout, navigation, and styling align with Twitter-inspired design system.
- [ ] Reviews feature fully functional (list/create/delete ± edit).
- [ ] API layer handles errors and integrates with backend endpoints.
- [ ] Weekly summary logged to `logs/week-05.md`.
