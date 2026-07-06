# Vendor Details API

Backend Developer (Fresher) interview assignment. A REST API that returns
complete vendor details — profile, category, uploaded documents, active
subscription plan, and customer reviews — in a single response, built with
**Django + Django REST Framework + PostgreSQL**.

## Endpoint

```
GET /api/vendor/{vendor_id}/
```

### Success response — `200 OK`

```json
{
    "success": true,
    "vendor": {
        "vendor_id": 1,
        "business_name": "Sharma General Store",
        "owner_name": "Ramesh Sharma",
        "mobile": "9876543210",
        "email": "ramesh@sharmastore.com",
        "address": "12 MG Road, Hyderabad, Telangana",
        "is_premium": true,
        "vendor_status": "Active"
    },
    "category": {
        "category_id": 1,
        "category_name": "Grocery Store"
    },
    "documents": [
        { "doc_id": 1, "doc_type": "Aadhaar", "doc_url": "/docs/aadhaar_1.pdf", "verification_status": "Verified" },
        { "doc_id": 3, "doc_type": "GST", "doc_url": "/docs/gst_1.pdf", "verification_status": "Pending" }
    ],
    "subscription_plan": {
        "plan_id": 1,
        "plan_name": "Gold Plan",
        "start_date": "2026-06-06",
        "expiry_date": "2026-09-04",
        "remaining_days": 60,
        "plan_status": "Active"
    },
    "reviews": {
        "average_rating": 4.25,
        "total_reviews": 6,
        "latest_reviews": [
            { "review_id": 6, "customer_name": "Deepak", "rating": 4.5, "review_text": "...", "review_date": "2026-07-06T10:13:37" }
        ]
    }
}
```

### Error responses

| Scenario | Status | Body |
|---|---|---|
| `vendor_id` is not a positive integer | `400 Bad Request` | `{"success": false, "error": "Invalid Vendor ID. Vendor ID must be a positive integer."}` |
| `vendor_id` does not exist | `404 Not Found` | `{"success": false, "error": "Vendor with ID <id> does not exist."}` |
| Unexpected / database error | `500 Internal Server Error` | `{"success": false, "error": "Internal server error while accessing the database."}` |

## How it works

The view (`vendors/views.py`) validates the `vendor_id` path parameter, then
issues five SQL queries through `django.db.connection.cursor()`:

1. **Vendor + Category** — `vendors LEFT JOIN categories` on `category_id`.
2. **Documents** — `vendor_documents INNER JOIN vendors` for all uploaded documents.
3. **Active subscription plan** — `subscription_plans INNER JOIN vendors`, filtered to `plan_status = 'Active'`, most recent expiry first. `remaining_days` is computed in Python from `expiry_date`.
4. **Review aggregate** — `COUNT` and `AVG(rating)` for the vendor.
5. **Latest 5 reviews** — same join, ordered by `review_date DESC LIMIT 5`.

Reviews are aggregated in a separate query (rather than joined directly into
the vendor query) to avoid row multiplication — joining a one-to-many
`reviews` table directly onto the vendor row would duplicate the vendor for
every review. All five results are merged into a single JSON payload.

Django models (`vendors/models.py`) mirror `database_schema.sql` and are kept
so the schema can also be managed via Django migrations; the API logic itself
uses raw SQL to satisfy the "proper SQL JOINs" requirement explicitly.

## Project structure

```
vendor_api/
├── manage.py
├── requirements.txt
├── .env.example
├── vendor_api/          # project settings, root urls
│   ├── settings.py
│   ├── urls.py
│   └── wsgi.py
└── vendors/             # app
    ├── models.py        # Vendor, Category, VendorDocument, SubscriptionPlan, Review
    ├── views.py          # VendorDetailView (raw SQL JOIN logic)
    ├── urls.py
    └── admin.py
```

## Setup & run locally

1. **Create and activate a virtual environment**
   ```bash
   python -m venv venv
   source venv/bin/activate        # Windows: venv\Scripts\activate
   ```

2. **Install dependencies**
   ```bash
   pip install -r requirements.txt
   ```

3. **Create the PostgreSQL database**
   ```bash
   createdb vendor_db
   psql -d vendor_db -f ../database_schema.sql
   ```
   (`database_schema.sql` is at the repository root, alongside this project
   folder; it creates all tables and inserts sample seed data.)

4. **Configure environment variables**
   ```bash
   cp .env.example .env
   # edit .env with your DB credentials, then export them, e.g.:
   export $(cat .env | xargs)
   ```

5. **Apply Django migrations** (creates Django's internal tables — `auth`,
   `admin`, `sessions`, etc. — the vendor tables already exist from step 3)
   ```bash
   python manage.py migrate
   ```

6. **Run the server**
   ```bash
   python manage.py runserver
   ```

7. **Test it**
   ```bash
   curl http://127.0.0.1:8000/api/vendor/1/
   ```

## Postman collection

Import `postman_collection.json` (repository root) into Postman. It includes:

- **Get Vendor Details - Success** — `GET /api/vendor/1/`
- **Get Vendor Details - Vendor Not Found** — `GET /api/vendor/9999/`
- **Get Vendor Details - Invalid Vendor ID** — `GET /api/vendor/abc/`

Update the `base_url` and `vendor_id` collection variables as needed.

## Validation & error handling

- `vendor_id` must be a positive integer — non-numeric or non-positive values return `400`.
- A `vendor_id` with no matching row returns `404` with a descriptive message.
- All database access is wrapped in `try/except` around `DatabaseError` and generic exceptions, logged server-side, and returned to the client as a generic `500` (no internal details leaked).
- The `category` field is `null` if a vendor has no assigned category.
- `subscription_plan` is `null` if the vendor has no currently active plan.
- `reviews.average_rating` defaults to `0` and `latest_reviews` to an empty list if the vendor has no reviews yet.

## Submission contents

- **Source Code** — this Django project (`vendor_api/`)
- **Database Schema (SQL)** — `database_schema.sql`
- **Postman Collection** — `postman_collection.json`
- **README File** — this file
