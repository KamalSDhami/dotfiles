.pragma library

// Mission Control window layout: rows of windows, no overlap, aspect ratios kept.
// items: [{ w, h }] already in reading order. Area W x H. `extra` = fixed height under every tile (caption).
// Returns [{ x, y, w, h }] (tile rect, caption sits under it) with the largest uniform scale <= maxScale that fits.
function packOrdered(items, W, H, gap, extra, maxScale) {
    const n = items.length

    function rowsFor(s) {
        const rows = []
        let row = []
        let rowW = 0
        for (let i = 0; i < n; i++) {
            const w = items[i].w * s
            if (row.length && rowW + gap + w > W) { rows.push(row); row = []; rowW = 0 }
            rowW += (row.length ? gap : 0) + w
            row.push(i)
        }
        rows.push(row)
        let total = 0
        for (const r of rows) {
            let rh = 0
            for (const i of r) rh = Math.max(rh, items[i].h * s)
            total += rh + extra
        }
        total += gap * (rows.length - 1)
        return total <= H ? rows : null
    }

    let lo = 0.01
    let hi = maxScale
    let rows = rowsFor(hi)
    let s = hi
    if (!rows) {
        for (let k = 0; k < 28; k++) {
            const mid = (lo + hi) / 2
            if (rowsFor(mid)) lo = mid; else hi = mid
        }
        s = lo
        rows = rowsFor(s)
    }

    let total = 0
    const heights = rows.map(r => {
        let rh = 0
        for (const i of r) rh = Math.max(rh, items[i].h * s)
        return rh
    })
    for (const h of heights) total += h + extra
    total += gap * (rows.length - 1)

    const out = new Array(n)
    let y = (H - total) / 2
    rows.forEach((r, ri) => {
        let rowW = gap * (r.length - 1)
        for (const i of r) rowW += items[i].w * s
        let x = (W - rowW) / 2
        for (const i of r) {
            const w = items[i].w * s
            const h = items[i].h * s
            out[i] = { x: x, y: y + (heights[ri] - h), w: w, h: h }
            x += w + gap
        }
        y += heights[ri] + extra + gap
    })
    return { s: s, out: out }
}

// Tries a few reading orders (as given, left-to-right, biggest first) and keeps the one that fits the largest scale,
// so a tall window does not end up wasting a whole row. Result is indexed like `items`.
function pack(items, W, H, gap, extra, maxScale) {
    const n = items.length
    if (n === 0) return []
    const idx = items.map((_, i) => i)
    const orders = [
        idx,
        idx.slice().sort((a, b) => (items[a].x - items[b].x) || (items[a].y - items[b].y)),
        idx.slice().sort((a, b) => items[b].w * items[b].h - items[a].w * items[a].h)
    ]
    let best = null
    for (const order of orders) {
        const r = packOrdered(order.map(i => items[i]), W, H, gap, extra, maxScale)
        if (!best || r.s > best.s * 1.02) best = { s: r.s, order: order, out: r.out }
    }
    const res = new Array(n)
    best.order.forEach((orig, k) => { res[orig] = best.out[k] })
    return res
}
