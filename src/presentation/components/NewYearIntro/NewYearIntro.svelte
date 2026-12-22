<script lang="ts">
  import { onMount } from 'svelte';
  import { asset } from '$app/paths';

  const poster = asset('/images/new-year-2027-frost.webp');
  const transitionMs = 1500;
  const flakes = Array.from({ length: 64 }, (_, i) => ({
    x: (i * 43.37) % 100,
    size: 2 + ((i * 7) % 5) * 0.95,
    duration: 1.05 + ((i * 0.17) % 0.8),
    delay: (i * 0.071) % 0.36,
  }));

  let dialog: HTMLDialogElement;
  let playGlint = $state(false);
  let glintEnded = $state(false);
  let closing = $state(false);
  let closeTimer: ReturnType<typeof setTimeout>;

  function dismiss() {
    if (closing) return;
    closing = true;
    closeTimer = setTimeout(() => {
      dialog.close();
      delete document.documentElement.dataset.newYearIntro;
    }, window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 0 : transitionMs);
  }

  onMount(() => {
    if (!document.documentElement.hasAttribute('data-new-year-intro')) return;
    dialog.showModal();
    playGlint = !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    try {
      sessionStorage.setItem('taltek-intro-2027', 'seen');
    } catch { /* Storage may be disabled. */ }
    const timer = setTimeout(dismiss, 5000 - transitionMs);
    return () => {
      clearTimeout(timer);
      clearTimeout(closeTimer);
      delete document.documentElement.dataset.newYearIntro;
    };
  });
</script>

<dialog bind:this={dialog} class="new-year-intro" class:closing aria-label="Новогоднее поздравление ТалТЭК Транс"
  oncancel={(event) => { event.preventDefault(); dismiss(); }}
  style:--transition-time={transitionMs + 'ms'}
  style:--poster={'url("' + poster + '")'}>
  <div class="card">
    <img src={poster} alt="Новый год. Новые смыслы. С наступающим 2027 годом!" fetchpriority="high" />
    {#if playGlint}
      <video class="glint" class:finished={glintEnded} aria-hidden="true"
        src={asset('/video/new-year-2027-glint.mp4')}
        autoplay muted playsinline disablepictureinpicture
        onended={() => (glintEnded = true)}></video>
    {/if}
    <!-- The source artwork clips the 7 at x=1277. Rejoin its two strokes
         in banner coordinates so the repair also covers the moving clip. -->
    <svg class="year-detail" viewBox="0 0 1920 1080" aria-hidden="true">
      <defs>
        <linearGradient id="seven-silver" x1="0" y1="0" x2="0" y2="1" gradientUnits="objectBoundingBox">
          <stop stop-color="#c1d1e9" />
          <stop offset=".54" stop-color="#c5d6e9" />
          <stop offset="1" stop-color="#d8e9f9" />
        </linearGradient>
      </defs>
      <path fill="url(#seven-silver)"
        d="M1275.8 926 H1287.8 Q1289.3 926 1288.4 927.4 L1275.3 943.7
           L1273.8 940.5 L1277.5 936 H1275.8 Z" />
    </svg>
  </div>
  {#if closing}
    <div class="snow" aria-hidden="true">
      {#each flakes as flake}
        <i style:left={flake.x + '%'} style:--size={flake.size + 'px'} style:--time={flake.duration + 's'} style:animation-delay={flake.delay + 's'}></i>
      {/each}
    </div>
  {/if}
  <button type="button" onclick={dismiss}>Пропустить</button>
</dialog>

<style>
  dialog {
    display: none;
    position: fixed;
    inset: 0;
    z-index: 9999;
    margin: 0;
    width: 100%;
    height: 100%;
    max-width: none;
    max-height: none;
    border: 0;
    padding: 0;
    overflow: hidden;
    background: transparent;
    color: white;
  }
  :global(html[data-new-year-intro]) dialog { display: grid; place-items: center; }
  :global(html:has(.new-year-intro[open])) { overflow: hidden; }
  dialog::backdrop { background: transparent; }
  dialog::before, .card, button { transition: opacity var(--transition-time) ease-in-out; }
  dialog.closing::before, .closing .card, .closing button { opacity: 0; }
  dialog::before {
    content: '';
    position: absolute;
    inset: -32px;
    background: linear-gradient(#101c32ab, #101c32cc), var(--poster) center / cover;
    background-color: #101c32;
    filter: blur(24px);
  }
  .card {
    position: relative;
    width: min(100vw, calc(100dvh * 16 / 9));
    aspect-ratio: 16 / 9;
    container-type: size;
  }
  /* Continue the frost from the exact edge pixels into wide viewports. */
  @media (min-aspect-ratio: 16/9) {
    .card::before, .card::after {
      content: '';
      position: absolute;
      inset-block: 0;
      width: calc((100vw - 100%) / 2 + 1px);
      background-image: var(--poster);
      background-size: auto 100%;
      background-repeat: repeat-x;
      transform: scaleX(-1);
    }
    .card::before { right: 100%; background-position: left center; }
    .card::after { left: 100%; background-position: right center; }
  }
  img, .snow { position: absolute; inset: 0; width: 100%; height: 100%; }
  .snow { pointer-events: none; animation: clear-snow var(--transition-time) linear both; }
  @keyframes clear-snow {
    0%, 68% { opacity: 1; }
    100% { opacity: 0; }
  }
  .snow i {
    position: absolute;
    top: -4%;
    width: var(--size);
    height: var(--size);
    border-radius: 50%;
    background: #fff;
    box-shadow: 0 0 4px #effaff;
    animation: drift var(--time) linear both;
  }
  @keyframes drift {
    0% { transform: translate(0, 0); opacity: 0; }
    12%, 83% { opacity: .8; }
    51% { transform: translate(1.7vw, 56dvh); }
    100% { transform: translate(.9vw, 110dvh); opacity: 0; }
  }
  /* The clip is the bottom 360 rows of the 1920 × 1080 reference. */
  .glint {
    position: absolute;
    inset: auto 0 0;
    width: 100%;
    height: calc(100% / 3);
    pointer-events: none;
    mask-image: linear-gradient(transparent, black 12%);
    transition: opacity 240ms linear;
  }
  .year-detail {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    pointer-events: none;
  }
  .glint.finished { opacity: 0; }
  button {
    position: absolute;
    right: max(16px, env(safe-area-inset-right));
    top: max(16px, env(safe-area-inset-top));
    min-height: 44px;
    padding: 0 18px;
    border: 1px solid #ffffff70;
    border-radius: 24px;
    background: #101c32ce;
    color: white;
    font: inherit;
    cursor: pointer;
  }
  @media (prefers-reduced-motion: reduce) {
    .snow, .glint { display: none; }
    dialog::before, .card, button { transition: none; }
  }
</style>
