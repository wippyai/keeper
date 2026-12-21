local time = require("time")
local token_usage_repo = require("token_usage_repo")

local M = {}

M.PERIOD = {
    TODAY = "today",
    WEEK = "week",
    MONTH = "month",
    CUSTOM = "custom"
}

local TOTAL_FIELDS = {
    "prompt_tokens",
    "completion_tokens",
    "thinking_tokens",
    "cache_read_tokens",
    "cache_write_tokens",
    "total_tokens",
    "request_count",
}

function M.get_time_range(period, start_param, end_param)
    local now = time.now()
    local now_unix = now:unix()

    local start_unix, end_unix
    if period == M.PERIOD.TODAY then
        start_unix = now_unix - (now_unix % 86400)
        end_unix = now_unix
    elseif period == M.PERIOD.WEEK then
        start_unix = now_unix - (7 * 86400)
        end_unix = now_unix
    elseif period == M.PERIOD.MONTH then
        start_unix = now_unix - (30 * 86400)
        end_unix = now_unix
    else
        start_unix = tonumber(start_param) or (now_unix - 86400)
        end_unix = tonumber(end_param) or now_unix
    end

    return {
        start_unix = start_unix,
        end_unix = end_unix,
        start_iso = time.unix(start_unix, 0):utc():format(time.RFC3339),
        end_iso = time.unix(end_unix, 0):utc():format(time.RFC3339),
        start_formatted = time.unix(start_unix, 0):format(time.RFC3339),
        end_formatted = time.unix(end_unix, 0):format(time.RFC3339),
        period = period,
    }
end

-- Validates period + optional custom range. Returns (tr, nil) on success,
-- (nil, message) on bad input so handlers can return 400 directly.
function M.validate_range(period, start_param, end_param)
    period = period or M.PERIOD.TODAY
    if period ~= M.PERIOD.TODAY and period ~= M.PERIOD.WEEK
        and period ~= M.PERIOD.MONTH and period ~= M.PERIOD.CUSTOM then
        return nil, "Invalid period parameter. Must be one of: today, week, month, custom"
    end
    if period == M.PERIOD.CUSTOM and (not start_param or not end_param) then
        return nil, "Custom period requires both start_time and end_time parameters"
    end
    return M.get_time_range(period, start_param, end_param)
end

-- Aggregates token fields across a list of rows.
function M.compute_totals(rows)
    local totals = {}
    for _, f in ipairs(TOTAL_FIELDS) do totals[f] = 0 end
    for _, row in ipairs(rows or {}) do
        for _, f in ipairs(TOTAL_FIELDS) do
            totals[f] = (totals[f] or 0) + (tonumber(row[f]) or 0)
        end
    end
    return totals
end

-- Annotates each row with .percentage based on row.total_tokens / grand total.
function M.apply_percentages(rows, total_tokens)
    if not total_tokens or total_tokens <= 0 then return end
    for _, row in ipairs(rows or {}) do
        row.percentage = math.floor((row.total_tokens / total_tokens) * 10000) / 100
    end
end

local function normalize_row(row: any): any
    row = type(row) == "table" and row or {}
    for _, field in ipairs(TOTAL_FIELDS) do
        if field ~= "total_tokens" then row[field] = tonumber(row[field]) or 0 end
    end
    -- Thinking/cache counters describe subsets or cache activity. They are
    -- useful detail, but are not extra billable tokens on top of input/output.
    row.total_tokens = row.prompt_tokens + row.completion_tokens
    return row
end

local function normalize_rows(rows: any): any
    local out = type(rows) == "table" and rows or {}
    for _, row in ipairs(out) do normalize_row(row) end
    return out
end

function M.query_summary(tr)
    local summary, err = token_usage_repo.get_summary(tr.start_unix, tr.end_unix)
    if not summary then return nil, err end
    return normalize_row({
        prompt_tokens = summary.total_prompt_tokens,
        completion_tokens = summary.total_completion_tokens,
        thinking_tokens = summary.total_thinking_tokens,
        cache_read_tokens = summary.total_cache_read_tokens,
        cache_write_tokens = summary.total_cache_write_tokens,
        request_count = summary.request_count,
    })
end

function M.query_by_model(tr)
    local rows, err = token_usage_repo.get_usage_by_model(tr.start_unix, tr.end_unix)
    if not rows then return nil, err end
    normalize_rows(rows)
    table.sort(rows, function(left, right) return left.total_tokens > right.total_tokens end)
    return rows
end

function M.query_by_user(tr)
    local rows, err = token_usage_repo.get_usage_by_user(tr.start_unix, tr.end_unix)
    if not rows then return nil, err end
    normalize_rows(rows)
    table.sort(rows, function(left, right) return left.total_tokens > right.total_tokens end)
    return rows
end

function M.query_by_time(tr, interval)
    local rows, err = token_usage_repo.get_usage_by_time(tr.start_unix, tr.end_unix, interval)
    if not rows then return nil, err end
    return normalize_rows(rows)
end

return M
