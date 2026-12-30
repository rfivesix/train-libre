// Symmetric loading in integer 1.25 kg units. Prefer heavier plates on ties.
const denominations = [20, 15, 10, 5, 2.5, 1.25];
function platesPerSide(total, handle) {
  const units = (total - handle) / 2.5;
  if (!Number.isInteger(units) || units < 0 || units > 120) throw new RangeError("Invalid load");
  const best = [[]];
  for (let i = 1; i <= units; i++) {
    for (const kg of denominations) {
      const rest = best[i - kg / 1.25];
      if (rest && (!best[i] || rest.length + 1 < best[i].length)) best[i] = [kg, ...rest];
    }
  }
  return best[units];
}

function loadWeights(props, kg, short, displayKg = kg) {
  const plates = platesPerSide(kg, short ? 2.5 : 20);
  const isHead = p => short
    ? /^(db_head_|db_cap_|sleeve_db_handle|spring_db_handle)/.test(p.id)
    : /^(plate_|spring_bar_shaft)/.test(p.id);
  const result = props.filter(p => !isHead(p));
  const handles = props.filter(p => short ? /^db_handle/.test(p.id) : p.id === "bar_shaft");
  for (const handle of handles) {
    const axis = "xyz".indexOf(handle.axis);
    const half = short ? handle.length / 2 : 0.679;
    for (const sign of [-1, 1]) {
      let offset = half;
      const side = sign < 0 ? "r" : "l";
      const part = (id, radius, length, finish) => {
        const at = [...handle.at];
        at[axis] += sign * (offset + length / 2);
        result.push({ ...handle, id, at, radius, length, finish, edge: 0.002 });
      };
      if (short) {
        // Fixed pro-style heads: one common diameter, increasing stack depth
        // and a sealed weight cap instead of a protruding sleeve and clip.
        const scale = Math.sqrt((kg - 2.5) / 60);
        const radius = 0.057 + 0.075 * scale;
        const stack = 0.022 + 0.119 * scale;
        const cap = Math.min(stack, 0.014 + 0.012 * scale);
        for (const [i, weight] of plates.entries()) {
          const length = (stack - cap) / plates.length;
          part(`db_head_${handle.id}_${i + 1}_g${weight * 1000}_${side}`, radius, length, "rubber");
          offset += length;
        }
        part(`db_cap_${handle.id}_g${Math.round(displayKg * 1000)}_${side}`, radius * (plates.length ? 0.89 : 1), cap, "rubber");
        continue;
      }
      for (const [i, weight] of plates.entries()) {
        const j = denominations.indexOf(weight);
        const radius = [225,198,165,130,100,78][j] / 1000;
        const length = [39,35,31,24,18,14][j] / 1000;
        part(`plate_${i+1}_g${weight*1000}_${side}`, radius, length, "rubber");
        offset += length + 0.001;
      }
      if (plates.length) part("spring_" + handle.id + "_" + side, .025, .018, "steel");
    }
  }
  return result;
}

/* Temporary preview settings. The source clips are never modified. */
function configurePreviewEquipment(motion, settings) {
  const copy = structuredClone(motion);
  for (const setup of Object.values(copy.setups || {})) {
    let props = setup.props;
    if (!Array.isArray(props)) continue;
    const record = Number.isFinite(settings.recordKg) && settings.recordKg > 0 ? settings.recordKg : null;
    const nearest = (kg, min, max) => Math.max(min, Math.min(max, Math.round(kg / 2.5) * 2.5));
    if (props.some(p => p.id === "bar_shaft")) {
      const total = record ?? settings.barbellKg ?? (20 + 40 * (settings.barbellPlates ?? 2));
      props = loadWeights(props, nearest(total, 20, 320), false);
    }
    const handles = props.filter(p => p.id.startsWith("db_handle")).length;
    if (handles && !record && settings.dumbbellKg == null) {
      // Existing app profiles specify head dimensions, not a fictional weight.
      const handle = props.find(p => p.id.startsWith("db_handle"));
      const axis = "xyz".indexOf(handle.axis);
      for (const head of props.filter(p => p.id.startsWith("db_head_"))) {
        head.radius = settings.dumbbellRadius ?? head.radius;
        head.length = settings.dumbbellLength ?? head.length;
        const sign = Math.sign(head.at[axis] - handle.at[axis]);
        head.at[axis] = handle.at[axis] + sign * (Math.round(handle.length * 500) / 1000 + head.length / 2);
      }
    } else if (handles) {
      // The log holds the combined load. Count real handles, including
      // alternating curls, rather than inferring laterality from clip names.
      const each = record ? record / handles : settings.dumbbellKg ?? 17.5;
      const nominal = nearest(each, 2.5, 62.5);
      props = loadWeights(props, nominal, true, Math.round(each * 100) / 100);
    }
    // Preserve each clip's own rest length, pulley ratio and active sides.
    for (const suffix of ["", "_r", "_l"]) {
      const top = props.find(p => p.id === "stack_plate_20" + suffix);
      if (!top?.slide) continue;
      const count = record ? Math.round(record / 5) : settings.stackPlates ?? 6;
      const active = Math.max(1, Math.min(20, count));
      for (let i = 1; i < 20; i++) {
        const plate = props.find(p => p.id === "stack_plate_" + i + suffix);
        if (!plate) continue;
        if (i > 20 - active) plate.slide = { ...top.slide };
        else delete plate.slide;
      }
    }
    setup.props = props;
  }
  return copy;
}

if (typeof module !== "undefined") module.exports = { configurePreviewEquipment, platesPerSide };
