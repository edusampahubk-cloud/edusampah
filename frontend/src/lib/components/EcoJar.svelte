<!-- Animated eco-enzyme jar: peels bob in amber liquid while gas bubbles rise. Decorative only. -->
<svg viewBox="0 0 220 260" role="img" aria-label="Ilustrasi toples eco-enzyme yang sedang berfermentasi">
	<defs>
		<linearGradient id="liquid" x1="0" y1="0" x2="0" y2="1">
			<stop offset="0" stop-color="#ffb74d" />
			<stop offset="1" stop-color="#bf6c1e" />
		</linearGradient>
		<clipPath id="jar"><path d="M40 70 h140 v150 a24 24 0 0 1 -24 24 h-92 a24 24 0 0 1 -24 -24 z" /></clipPath>
	</defs>
	<rect x="52" y="40" width="116" height="26" rx="8" fill="#558b2f" />
	<rect x="46" y="62" width="128" height="12" rx="6" fill="#33691e" />
	<g clip-path="url(#jar)">
		<rect x="30" y="70" width="160" height="200" fill="#fffde7" />
		<path class="wave" d="M20 112 q22 -10 44 0 t44 0 t44 0 t44 0 t44 0 t44 0 t44 0 t44 0 v160 h-352 z" fill="url(#liquid)" opacity="0.9" />
		<text class="peel p1" x="70" y="170" font-size="26">🍊</text>
		<text class="peel p2" x="120" y="200" font-size="24">🍍</text>
		<text class="peel p3" x="95" y="230" font-size="22">🍎</text>
		{#each [60, 90, 115, 140, 160, 78, 132] as x, i (i)}
			<circle class="bubble" cx={x} cy="240" r={3 + (i % 3)} fill="#fff" opacity="0.7" style="animation-delay: {i * 0.55}s" />
		{/each}
	</g>
	<path d="M40 70 h140 v150 a24 24 0 0 1 -24 24 h-92 a24 24 0 0 1 -24 -24 z" fill="none" stroke="#33691e" stroke-width="4" />
	<path d="M56 90 v110" stroke="#fff" stroke-width="6" stroke-linecap="round" opacity="0.5" />
	<rect x="76" y="132" width="68" height="26" rx="6" fill="#fff" opacity="0.92" />
	<text x="110" y="149" font-size="11" font-weight="800" fill="#33691e" text-anchor="middle" font-family="system-ui, sans-serif">ECO-ENZYME</text>
</svg>

<style>
	svg { width: 100%; max-width: 260px; height: auto; display: block; margin: 0 auto; }
	.wave { animation: wave 4s linear infinite; }
	.peel { animation: bob 4s ease-in-out infinite; }
	.p2 { animation-delay: -1.3s; }
	.p3 { animation-delay: -2.6s; }
	.bubble { animation: rise 3.8s ease-in infinite; }
	@keyframes wave { from { transform: translateX(0); } to { transform: translateX(-88px); } }
	@keyframes bob { 0%, 100% { transform: translateY(0) rotate(-6deg); } 50% { transform: translateY(-8px) rotate(6deg); } }
	@keyframes rise {
		0% { transform: translateY(0); opacity: 0; }
		15% { opacity: 0.8; }
		90% { opacity: 0.6; }
		100% { transform: translateY(-140px); opacity: 0; }
	}
</style>
