# Week 3 — Backend Development I (Nov 15-21, 2025)

**Focus:** Stand up the MySQL database, configure the Express project, and implement Reviews, Complaints, and Profile services with full CRUD.

---

## Day 15 • Nov 15, Friday • 2 hours
- **Tasks:** Provision Campus Voice MySQL database; execute schema scripts; seed sample data; confirm referential integrity.
- **Learning:** `03_DATABASE/02_SETUP_GUIDE.md`.
- **Deliverables:** Database online with tables populated; connection verified via Workbench and CLI.
- **Time Split:** 60 min setup, 60 min validation.

## Day 16 • Nov 16, Saturday • 3 hours
- **Tasks:** Initialise Express project; configure environment variables; set up MySQL pool/ORM; implement base server entry.
- **Learning:** `04_BACKEND/01_SETUP.md`, [Node Best Practices](https://github.com/goldbergyoni/nodebestpractices).
- **Deliverables:** Running Express app with DB connection test route; `.env.example` committed; `config/database.js` (or equivalent) built.
- **Time Split:** 90 min project setup, 60 min config, 30 min smoke test.

## Day 17 • Nov 17, Sunday • 3 hours
- **Tasks:** Build Reviews service layer; implement CRUD operations; add validation and error handling.
- **Learning:** `04_BACKEND/02_REVIEWS_SERVICE.md`, [Express Error Handling](https://expressjs.com/en/guide/error-handling.html).
- **Deliverables:** `reviewsService` complete; unit tests for service (optional); code committed on feature branch.
- **Time Split:** 120 min implementation, 60 min testing.

## Day 18 • Nov 18, Monday • 2 hours
- **Tasks:** Create Reviews API routes; wire to service layer; write request validation; test with Postman.
- **Learning:** `04_BACKEND/03_REVIEWS_ROUTES.md`.
- **Deliverables:** Reviews routes responding for GET/POST/PUT/DELETE; Postman tests recorded; API doc updated.
- **Time Split:** 60 min route coding, 60 min testing/documentation.

## Day 19 • Nov 19, Tuesday • 2 hours
- **Tasks:** Implement Complaints service with extra fields (status, priority); ensure validation and error paths.
- **Learning:** `04_BACKEND/04_COMPLAINTS_SERVICE.md`.
- **Deliverables:** Service functions for list/filter/create/update/delete; validation logic covering enums and required fields.
- **Time Split:** 90 min implementation, 30 min verification.

## Day 20 • Nov 20, Wednesday • 2 hours
- **Tasks:** Expose Complaints routes; support filtering by query params; expand Postman collection; document responses.
- **Learning:** `04_BACKEND/05_COMPLAINTS_ROUTES.md`, [Express req.query](https://expressjs.com/en/api.html#req.query).
- **Deliverables:** Complaints endpoints operational; Postman tests with filters; docs updated with query examples.
- **Time Split:** 90 min coding, 30 min testing.

## Day 21 • Nov 21, Thursday • 2 hours
- **Tasks:** Implement Profile service; handle uniqueness constraints (email); ensure friendly error messages.
- **Learning:** `04_BACKEND/06_PROFILE_SERVICE.md`, [express-validator](https://www.npmjs.com/package/express-validator).
- **Deliverables:** Profile CRUD working; validation for email/name fields; service tests (optional).
- **Time Split:** 90 min service coding, 30 min tests.

---

**End-of-Week Checklist**
- [ ] Database ready with realistic seed data.
- [ ] Express app structured with services, routes, and config modules.
- [ ] Reviews, Complaints, and Profile services operational.
- [ ] Postman collection covering all CRUD operations.
- [ ] Feature branches merged after peer/self review; notes logged in `logs/week-03.md`.
