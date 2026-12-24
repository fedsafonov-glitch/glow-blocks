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
