# Testing and security

## Testing

- Backend pytest counts differ by variant (see functional evaluation).
- Frontend unit tests exist unevenly; quantity ≠ quality.
- Coverage percentages were not treated as authoritative without tooling evidence in the pack.

## Security (observed differences; not a full audit)

- Password hashing via bcrypt across variants.
- Session cookie strategies differ (HttpOnly common; Secure flags / expiry policies uneven).
- Some variants store access tokens in `localStorage` (XSS-sensitive) vs cookie-forwarded sessions.
- Project membership authorization present but depth varies.
- Variant A showed some stronger session-handling choices despite lower efficiency.

**Do not certify any variant as production-secure** from this experiment alone.
