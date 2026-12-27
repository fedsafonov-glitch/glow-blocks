(() => {
  const canvas = document.getElementById("blocks");
  if (!canvas) {
    return;
  }
  const ctx = canvas.getContext("2d");
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const sources = Array.from({ length: 6 }, (_, i) => `assets/amber_${i}.png`);
  const images = [];
  let width = 0;
  let height = 0;
  let dpr = 1;
  let particles = [];
  let lastFrame = 0;
  let resizeTimer = 0;

  const random = (min, max) => min + Math.random() * (max - min);

  function loadImages() {
    return Promise.all(
      sources.map(
        (source) =>
          new Promise((resolve) => {
            const img = new Image();
            img.onload = () => resolve(img);
            img.onerror = () => resolve(null);
            img.src = source;
          }),
      ),
    );
  }

  function createParticles() {
    const count = reducedMotion ? 14 : Math.round(Math.min(24, Math.max(12, width / 70)));
    particles = [];
    for (let i = 0; i < count; i++) {
      const img = images[Math.floor(Math.random() * images.length)];
      if (!img) {
        continue;
      }
      const size = random(42, 110) * (width < 600 ? 0.8 : 1);
      particles.push({
        img,
        x: random(-size, width + size),
        y: random(-size, height + size),
        size,
        rotation: random(0, Math.PI * 2),
        vx: random(-13, 13),
        vy: reducedMotion ? 0 : random(-32, -11),
        spin: reducedMotion ? 0 : random(-0.15, 0.15),
        alpha: random(0.32, 0.78),
      });
    }
  }

  function resize() {
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    width = window.innerWidth;
    height = window.innerHeight;
    canvas.width = Math.round(width * dpr);
    canvas.height = Math.round(height * dpr);
    canvas.style.width = `${width}px`;
    canvas.style.height = `${height}px`;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    createParticles();
    if (reducedMotion) {
      draw();
    }
  }

  function draw() {
    ctx.clearRect(0, 0, width, height);
    for (const particle of particles) {
      ctx.save();
      ctx.translate(particle.x, particle.y);
      ctx.rotate(particle.rotation);
      ctx.globalAlpha = particle.alpha;
      ctx.drawImage(particle.img, -particle.size / 2, -particle.size / 2, particle.size, particle.size);
      ctx.restore();
    }
  }

  function tick(now) {
    if (reducedMotion) {
      return;
    }
    const dt = Math.min((now - lastFrame) / 1000, 0.05);
    lastFrame = now;
    for (const particle of particles) {
      particle.x += particle.vx * dt;
      particle.y += particle.vy * dt;
      particle.rotation += particle.spin * dt;
      if (particle.y < -particle.size) {
        particle.y = height + particle.size;
        particle.x = random(-particle.size, width + particle.size);
      }
      if (particle.x < -particle.size) {
        particle.x = width + particle.size;
      } else if (particle.x > width + particle.size) {
        particle.x = -particle.size;
      }
    }
    draw();
    requestAnimationFrame(tick);
  }

  loadImages().then((loaded) => {
    images.push(...loaded);
    resize();
    if (!reducedMotion) {
      requestAnimationFrame((now) => {
        lastFrame = now;
        tick(now);
      });
    }
  });

  window.addEventListener("resize", () => {
    clearTimeout(resizeTimer);
    resizeTimer = window.setTimeout(resize, 120);
  });
})();

(() => {
  const canvas = document.getElementById("snow");
  if (!canvas) {
    return;
  }
  const ctx = canvas.getContext("2d");
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const TAU = Math.PI * 2;
  const snowShadeDeep = "rgba(77, 122, 204, 0.16)";
  const snowShade = "rgba(133, 179, 245, 0.44)";
  const snowFill = "rgba(230, 242, 255, 0.96)";
  const snowHighlight = "rgba(255, 255, 255, 0.72)";
  const layers = [
    {
      count: 18,
      size: [1.5, 3.8],
      alpha: [0.22, 0.4],
      speed: [12, 26],
      sway: [6, 16],
      detail: 0,
      spin: [0, 0.5],
    },
    {
      count: 14,
      size: [5, 10],
      alpha: [0.46, 0.72],
      speed: [24, 42],
      sway: [10, 26],
      detail: 1,
      spin: [-0.7, 0.7],
    },
    {
      count: 8,
      size: [12, 22],
      alpha: [0.64, 0.9],
      speed: [42, 64],
      sway: [18, 38],
      detail: 2,
      spin: [-0.5, 0.5],
    },
  ];
  let width = 0;
  let height = 0;
  let dpr = 1;
  let flakes = [];
  let time = 0;
  let lastFrame = 0;
  let resizeTimer = 0;
  let scrollTimer = 0;

  const random = (min, max) => min + Math.random() * (max - min);

  function createFlakes() {
    flakes = [];
    const sizeScale = Math.min(1.2, Math.max(0.85, width / 1280));
    for (const layer of layers) {
      for (let i = 0; i < layer.count; i++) {
        const size = random(layer.size[0], layer.size[1]) * sizeScale;
        flakes.push({
          x: random(-24, width + 24),
          y: random(-20, height),
          size,
          alpha: random(layer.alpha[0], layer.alpha[1]),
          speed: random(layer.speed[0], layer.speed[1]) * sizeScale,
          sway: random(layer.sway[0], layer.sway[1]) * sizeScale,
          phase: random(0, TAU),
          swaySpeed: random(0.35, 0.95),
          rotation: random(0, TAU),
          spin: random(layer.spin[0], layer.spin[1]),
          detail: layer.detail,
        });
      }
    }
  }

  function resize() {
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    width = window.innerWidth;
    height = window.innerHeight;
    canvas.width = Math.round(width * dpr);
    canvas.height = Math.round(height * dpr);
    canvas.style.width = `${width}px`;
    canvas.style.height = `${height}px`;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    createFlakes();
    if (reducedMotion) {
      draw();
    }
  }

  function ellipse(cx, cy, rx, ry, color) {
    if (rx <= 0 || ry <= 0) {
      return;
    }
    ctx.beginPath();
    ctx.ellipse(cx, cy, rx, ry, 0, 0, TAU);
    ctx.fillStyle = color;
    ctx.fill();
  }

  function drawDrifts(bottom, fade) {
    if (fade <= 0.01) {
      return;
    }
    const vertical = Math.min(1, Math.max(0.55, height / 1280)) * fade;
    const driftScale = Math.min(1.22, Math.max(1, width / 720));
    const rims = [
      [0.07, 34, 0.23, 128],
      [0.34, 44, 0.2, 96],
      [0.67, 32, 0.25, 138],
      [0.95, 38, 0.21, 112],
    ];
    const fronts = [
      [0.06, 47, 0.205, 110],
      [0.34, 55, 0.175, 82],
      [0.66, 45, 0.225, 120],
      [0.94, 51, 0.185, 96],
    ];
    const glints = [
      [0.1, 58, 0.55],
      [0.28, 18, 0.35],
      [0.48, 24, 0.4],
      [0.72, 64, 0.55],
      [0.9, 38, 0.36],
    ];
    ellipse(width * 0.5, bottom + 32 * vertical, width * 0.62, 112 * driftScale * vertical, snowShadeDeep);
    ctx.fillStyle = snowFill;
    ctx.fillRect(-60, bottom - 14 * driftScale * vertical, width + 120, 30 * driftScale * vertical);
    for (const [fx, oy, frx, ry] of rims) {
      ellipse(width * fx, bottom + oy * vertical, width * frx, ry * driftScale * vertical, snowShade);
    }
    for (const [fx, oy, frx, ry] of fronts) {
      const cx = width * fx;
      const rx = width * frx;
      const h = ry * driftScale * vertical;
      ellipse(cx, bottom + oy * vertical, rx, h, snowFill);
      ellipse(cx - rx * 0.18, bottom + oy * vertical - h * 0.3, rx * 0.58, h * 0.42, snowHighlight);
    }
    for (const [fx, oy, baseAlpha] of glints) {
      const twinkle = 0.55 + 0.45 * Math.sin(time * 1.8 + fx * 37);
      const alpha = baseAlpha * Math.max(0, Math.min(1, twinkle));
      const gx = width * fx;
      const gy = bottom - oy * driftScale * vertical;
      const gs = 4.5 * driftScale;
      ctx.strokeStyle = `rgba(255, 255, 255, ${alpha})`;
      ctx.lineWidth = 1.2;
      ctx.beginPath();
      ctx.moveTo(gx - gs * 1.8, gy);
      ctx.lineTo(gx + gs * 1.8, gy);
      ctx.moveTo(gx, gy - gs * 0.75);
      ctx.lineTo(gx, gy + gs * 0.75);
      ctx.stroke();
      ctx.fillStyle = `rgba(255, 255, 255, ${alpha})`;
      ctx.beginPath();
      ctx.arc(gx, gy, Math.max(1, gs * 0.24), 0, TAU);
      ctx.fill();
    }
  }

  function drawFlake(flake) {
    const x = flake.x + Math.sin(time * flake.swaySpeed + flake.phase) * flake.sway;
    const y = flake.y;
    const twinkle = 0.88 + 0.12 * Math.sin(time * 1.6 + flake.phase * 1.7);
    const alpha = flake.alpha * twinkle;
    if (flake.detail === 0) {
      ctx.fillStyle = `rgba(235, 247, 255, ${alpha * 0.82})`;
      ctx.beginPath();
      ctx.arc(x, y, flake.size, 0, TAU);
      ctx.fill();
      return;
    }
    const size = flake.size;
    const white = `rgba(247, 252, 255, ${alpha})`;
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(flake.rotation);
    ctx.fillStyle = `rgba(199, 230, 255, ${alpha * 0.1})`;
    ctx.beginPath();
    ctx.arc(0, 0, size * 1.35, 0, TAU);
    ctx.fill();
    let lineWidth = Math.max(1.15, size * 0.085);
    if (flake.detail >= 2) {
      lineWidth = Math.max(1.5, size * 0.072);
    }
    ctx.strokeStyle = white;
    ctx.lineCap = "round";
    ctx.lineWidth = lineWidth;
    for (let i = 0; i < 6; i++) {
      const angle = (TAU * i) / 6;
      const dx = Math.cos(angle);
      const dy = Math.sin(angle);
      ctx.beginPath();
      ctx.moveTo(0, 0);
      ctx.lineTo(dx * size, dy * size);
      ctx.stroke();
      if (flake.detail === 1) {
        if (size >= 7.5) {
          const base = size * 0.64;
          const branch = size * 0.22;
          ctx.lineWidth = lineWidth * 0.72;
          ctx.beginPath();
          for (const side of [-1, 1]) {
            const ba = angle + (side * Math.PI) / 3;
            ctx.moveTo(dx * base, dy * base);
            ctx.lineTo(dx * base + Math.cos(ba) * branch, dy * base + Math.sin(ba) * branch);
          }
          ctx.stroke();
          ctx.lineWidth = lineWidth;
        }
      } else if (flake.detail >= 2) {
        ctx.lineWidth = lineWidth * 0.7;
        for (const frac of [0.42, 0.68]) {
          const base = size * frac;
          const branch = size * (frac < 0.5 ? 0.28 : 0.2);
          ctx.beginPath();
          for (const side of [-1, 1]) {
            const ba = angle + (side * Math.PI) / 3;
            ctx.moveTo(dx * base, dy * base);
            ctx.lineTo(dx * base + Math.cos(ba) * branch, dy * base + Math.sin(ba) * branch);
          }
          ctx.stroke();
        }
        ctx.lineWidth = lineWidth;
      }
    }
    if (flake.detail >= 2 && size >= 14) {
      ctx.lineWidth = Math.max(1, lineWidth * 0.62);
      ctx.beginPath();
      for (let i = 0; i <= 6; i++) {
        const angle = (TAU * i) / 6;
        const px = Math.cos(angle) * size * 0.32;
        const py = Math.sin(angle) * size * 0.32;
        if (i === 0) {
          ctx.moveTo(px, py);
        } else {
          ctx.lineTo(px, py);
        }
      }
      ctx.stroke();
      ctx.lineWidth = lineWidth;
    }
    ctx.fillStyle = white;
    ctx.beginPath();
    ctx.arc(0, 0, Math.max(1, size * 0.1), 0, TAU);
    ctx.fill();
    ctx.restore();
  }

  function draw() {
    ctx.clearRect(0, 0, width, height);
    for (const flake of flakes) {
      drawFlake(flake);
    }
    const scrollY = window.scrollY || 0;
    const heroFade = 1 - scrollY / 420;
    if (heroFade > 0.01) {
      drawDrifts(height, heroFade);
    }
    const pageBottom = document.documentElement.scrollHeight - scrollY;
    if (pageBottom < height + 260) {
      drawDrifts(pageBottom, 1);
    }
  }

  function tick(now) {
    if (reducedMotion) {
      return;
    }
    const dt = Math.min((now - lastFrame) / 1000, 0.05);
    lastFrame = now;
    time += dt;
    for (const flake of flakes) {
      flake.y += flake.speed * dt;
      flake.rotation += flake.spin * dt;
      if (flake.y > height + 48) {
        flake.y = -flake.size * 2 - 8;
      }
    }
    draw();
    requestAnimationFrame(tick);
  }

  resize();
  if (!reducedMotion) {
    requestAnimationFrame((now) => {
      lastFrame = now;
      tick(now);
    });
  }
  window.addEventListener("resize", () => {
    clearTimeout(resizeTimer);
    resizeTimer = window.setTimeout(resize, 120);
  });
  window.addEventListener(
    "scroll",
    () => {
      if (!reducedMotion) {
        return;
      }
      clearTimeout(scrollTimer);
      scrollTimer = window.setTimeout(draw, 40);
    },
    { passive: true },
  );
})();
