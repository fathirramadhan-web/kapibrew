use crate::catalog::default_craft_tiers;
use crate::models::{AppState, CraftCount, FocusSession, StatsBucket, StatsReport};
use std::collections::{BTreeMap, BTreeSet};

pub fn parse_ymd(date_str: &str) -> Option<(i32, u32, u32)> {
    let parts: Vec<&str> = date_str.split('-').collect();
    if parts.len() != 3 {
        return None;
    }
    let y: i32 = parts[0].parse().ok()?;
    let m: u32 = parts[1].parse().ok()?;
    let d: u32 = parts[2].parse().ok()?;
    if !(1..=12).contains(&m) || !(1..=31).contains(&d) {
        return None;
    }
    Some((y, m, d))
}

pub fn days_from_civil(y: i32, m: u32, d: u32) -> i64 {
    let y = y - if m <= 2 { 1 } else { 0 };
    let era = if y >= 0 { y } else { y - 399 } / 400;
    let yoe = (y - era * 400) as u32;
    let doy = (153 * (m + if m > 2 { 0 } else { 12 } - 3) + 2) / 5 + d - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    (era as i64) * 146097 + (doe as i64) - 719468
}

pub fn civil_from_days(z: i64) -> (i32, u32, u32) {
    let z = z + 719468;
    let era = if z >= 0 { z } else { z - 146096 } / 146097;
    let doe = (z - era * 146097) as u32;
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
    let y = (yoe as i64) + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = mp + if mp < 10 { 3 } else { 0 } - if mp >= 10 { 9 } else { 0 };
    let y = y + if m <= 2 { 1 } else { 0 };
    (y as i32, m, d)
}

pub fn format_ymd(y: i32, m: u32, d: u32) -> String {
    format!("{:04}-{:02}-{:02}", y, m, d)
}

pub fn weekday_mon0(y: i32, m: u32, d: u32) -> usize {
    let days = days_from_civil(y, m, d);
    ((days + 3).rem_euclid(7)) as usize
}

pub fn days_in_month(y: i32, m: u32) -> u32 {
    match m {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 => {
            if (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0) {
                29
            } else {
                28
            }
        }
        _ => 30,
    }
}

fn compute_streaks(all_sessions: &[FocusSession], anchor_ymd: &str) -> (u32, u32) {
    let mut active_days: BTreeSet<i64> = BTreeSet::new();
    for s in all_sessions {
        if s.completed {
            if let Some((y, m, d)) = parse_ymd(&s.date_key) {
                active_days.insert(days_from_civil(y, m, d));
            }
        }
    }
    if active_days.is_empty() {
        return (0, 0);
    }

    let mut best = 0u32;
    let mut run = 0u32;
    let mut prev: Option<i64> = None;
    for &day in &active_days {
        if let Some(p) = prev {
            if day == p + 1 {
                run += 1;
            } else {
                run = 1;
            }
        } else {
            run = 1;
        }
        if run > best {
            best = run;
        }
        prev = Some(day);
    }

    let mut current = 0u32;
    if let Some((ay, am, ad)) = parse_ymd(anchor_ymd) {
        let today_ord = days_from_civil(ay, am, ad);
        let mut cursor = if active_days.contains(&today_ord) {
            Some(today_ord)
        } else if active_days.contains(&(today_ord - 1)) {
            Some(today_ord - 1)
        } else {
            None
        };
        while let Some(day) = cursor {
            if active_days.contains(&day) {
                current += 1;
                cursor = Some(day - 1);
            } else {
                break;
            }
        }
    }

    (current, best)
}

fn build_report(
    filtered: &[&FocusSession],
    all_sessions: &[FocusSession],
    anchor_ymd: &str,
    buckets: Vec<StatsBucket>,
) -> StatsReport {
    let mut total_sec = 0u32;
    let mut completed_sessions = 0u32;
    let mut failed_sessions = 0u32;
    let mut total_leaves_earned = 0u32;
    let mut total_yuzu_earned = 0u32;
    let mut craft_map: BTreeMap<String, u32> = BTreeMap::new();

    for s in filtered {
        if s.completed {
            total_sec += s.actual_sec;
            completed_sessions += 1;
            total_leaves_earned += s.leaves_earned;
            total_yuzu_earned += s.yuzu_earned;
        } else {
            failed_sessions += 1;
        }
        *craft_map.entry(s.craft_tier_id.clone()).or_insert(0) += 1;
    }

    let total_count = completed_sessions + failed_sessions;
    let completion_rate_pct = if total_count == 0 {
        0
    } else {
        ((completed_sessions * 100) + (total_count / 2)) / total_count
    };

    let tiers = default_craft_tiers();
    let mut craft_breakdown = Vec::new();
    for t in tiers {
        if let Some(&count) = craft_map.get(&t.id) {
            if count > 0 {
                craft_breakdown.push(CraftCount {
                    tier_id: t.id,
                    name: t.name,
                    count,
                });
            }
        }
    }

    let mut recent: Vec<FocusSession> = filtered.iter().map(|s| (*s).clone()).collect();
    recent.sort_by(|a, b| b.ended_at_ms.cmp(&a.ended_at_ms));
    recent.truncate(20);

    let (current_streak_days, best_streak_days) = compute_streaks(all_sessions, anchor_ymd);

    StatsReport {
        total_minutes: total_sec / 60,
        completed_sessions,
        failed_sessions,
        completion_rate_pct,
        current_streak_days,
        best_streak_days,
        total_leaves_earned,
        total_yuzu_earned,
        buckets,
        craft_breakdown,
        recent_sessions: recent,
    }
}

pub fn stats_summary(state: &AppState, anchor_ymd: &str) -> StatsReport {
    let all_refs: Vec<&FocusSession> = state.sessions.iter().collect();
    let mut daily_map: BTreeMap<String, (u32, u32)> = BTreeMap::new();
    if let Some((ay, am, ad)) = parse_ymd(anchor_ymd) {
        let end_ord = days_from_civil(ay, am, ad);
        for offset in (0..7).rev() {
            let (y, m, d) = civil_from_days(end_ord - offset);
            daily_map.insert(format_ymd(y, m, d), (0, 0));
        }
    }
    for s in &all_refs {
        if s.completed {
            if let Some(entry) = daily_map.get_mut(&s.date_key) {
                entry.0 += s.actual_sec;
                entry.1 += 1;
            }
        }
    }
    let buckets = daily_map
        .into_iter()
        .map(|(k, (sec, cnt))| StatsBucket {
            label: k[5..].to_string(),
            minutes: sec / 60,
            sessions: cnt,
        })
        .collect();
    build_report(&all_refs, &state.sessions, anchor_ymd, buckets)
}

pub fn stats_day(state: &AppState, date_ymd: &str) -> StatsReport {
    let filtered: Vec<&FocusSession> = state
        .sessions
        .iter()
        .filter(|s| s.date_key == date_ymd)
        .collect();

    let mut hour_sec = [0u32; 24];
    let mut hour_cnt = [0u32; 24];
    for s in &filtered {
        if s.completed {
            let h = (s.hour as usize).min(23);
            hour_sec[h] += s.actual_sec;
            hour_cnt[h] += 1;
        }
    }

    let buckets = (0..24)
        .map(|h| StatsBucket {
            label: format!("{:02}", h),
            minutes: hour_sec[h] / 60,
            sessions: hour_cnt[h],
        })
        .collect();

    build_report(&filtered, &state.sessions, date_ymd, buckets)
}

pub fn stats_week(state: &AppState, anchor_ymd: &str) -> StatsReport {
    let (ay, am, ad) = parse_ymd(anchor_ymd).unwrap_or((2026, 12, 8));
    let wd = weekday_mon0(ay, am, ad) as i64;
    let mon_ord = days_from_civil(ay, am, ad) - wd;
    let labels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

    let mut day_keys = Vec::with_capacity(7);
    for i in 0..7 {
        let (y, m, d) = civil_from_days(mon_ord + i as i64);
        day_keys.push(format_ymd(y, m, d));
    }

    let filtered: Vec<&FocusSession> = state
        .sessions
        .iter()
        .filter(|s| day_keys.contains(&s.date_key))
        .collect();

    let mut buckets = Vec::with_capacity(7);
    for (i, key) in day_keys.iter().enumerate() {
        let mut sec = 0u32;
        let mut cnt = 0u32;
        for s in &filtered {
            if s.completed && &s.date_key == key {
                sec += s.actual_sec;
                cnt += 1;
            }
        }
        buckets.push(StatsBucket {
            label: labels[i].into(),
            minutes: sec / 60,
            sessions: cnt,
        });
    }

    build_report(&filtered, &state.sessions, anchor_ymd, buckets)
}

pub fn stats_month(state: &AppState, year: i32, month: u32) -> StatsReport {
    let prefix = format!("{:04}-{:02}-", year, month);
    let dim = days_in_month(year, month);
    let anchor = format!("{:04}-{:02}-{:02}", year, month, dim);

    let filtered: Vec<&FocusSession> = state
        .sessions
        .iter()
        .filter(|s| s.date_key.starts_with(&prefix))
        .collect();

    let mut buckets = Vec::with_capacity(dim as usize);
    for d in 1..=dim {
        let key = format_ymd(year, month, d);
        let mut sec = 0u32;
        let mut cnt = 0u32;
        for s in &filtered {
            if s.completed && s.date_key == key {
                sec += s.actual_sec;
                cnt += 1;
            }
        }
        buckets.push(StatsBucket {
            label: format!("{}", d),
            minutes: sec / 60,
            sessions: cnt,
        });
    }

    build_report(&filtered, &state.sessions, &anchor, buckets)
}

pub fn stats_year(state: &AppState, year: i32) -> StatsReport {
    let prefix = format!("{:04}-", year);
    let anchor = format!("{:04}-12-31", year);
    let month_labels = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];

    let filtered: Vec<&FocusSession> = state
        .sessions
        .iter()
        .filter(|s| s.date_key.starts_with(&prefix))
        .collect();

    let mut buckets = Vec::with_capacity(12);
    for m in 1..=12u32 {
        let m_prefix = format!("{:04}-{:02}-", year, m);
        let mut sec = 0u32;
        let mut cnt = 0u32;
        for s in &filtered {
            if s.completed && s.date_key.starts_with(&m_prefix) {
                sec += s.actual_sec;
                cnt += 1;
            }
        }
        buckets.push(StatsBucket {
            label: month_labels[(m - 1) as usize].into(),
            minutes: sec / 60,
            sessions: cnt,
        });
    }

    build_report(&filtered, &state.sessions, &anchor, buckets)
}
