#!/usr/bin/env python3
"""Runs sql/002_membership_due.sql on bowlcontrol with the staff tool's login (portal_admin.connect, reads MC's lib/db.ts).
python3 apply_002.py <path to 002_membership_due.sql> [<path to portal_admin.py dir>]"""
import os, sys
sql_path = sys.argv[1]
sys.path.insert(0, sys.argv[2] if len(sys.argv) > 2 else os.path.expanduser("~/bowler-portal/tools"))
import portal_admin  # noqa: E402
conn = portal_admin.connect()
with conn, conn.cursor() as cur:
    cur.execute(open(sql_path, encoding="utf-8").read())
    cur.execute("SELECT membership_required_from, membership_due_on, suncity.portal_membership_required(2027), suncity.portal_current_season() FROM suncity.portal_settings")
    print("  portal settings: needed from %s, due %s; needed for 2027 today: %s (season now %s)" % cur.fetchone())
conn.close()
