-- Applies only the memberships-due change (4 Dec 2026) without re-running 001. Same text as in 001. Safe to run again.
-- Memberships due date (Morty, 4 Dec 2026: "2027 memberships ... due as at the 28th February"). In the season of
-- that date, membership is needed only from that day on. Set on Mission Control's Season Dates card.
ALTER TABLE suncity.portal_settings ADD COLUMN IF NOT EXISTS membership_due_on date;
UPDATE suncity.portal_settings SET membership_due_on = DATE '2027-02-28' WHERE membership_due_on IS NULL;

CREATE OR REPLACE FUNCTION suncity.portal_membership_required(p_year integer DEFAULT NULL) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = pg_catalog, suncity AS $$
    SELECT y >= coalesce(s.membership_required_from, 2027)
           AND NOT (s.membership_due_on IS NOT NULL
                    AND extract(year FROM s.membership_due_on)::integer = y
                    AND (now() AT TIME ZONE 'Australia/Brisbane')::date < s.membership_due_on)
    FROM (SELECT coalesce(p_year, suncity.portal_current_season()) AS y) t
    LEFT JOIN suncity.portal_settings s ON true
$$;
