<!-- Animated illustration: everyday waste drops into the right sorting bin. Decorative only. -->
<svg viewBox="0 0 420 320" role="img" aria-label="Ilustrasi sampah dibuang ke empat tempat sampah terpilah">
	<defs>
		<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
			<stop offset="0" stop-color="#e8f5e9" />
			<stop offset="1" stop-color="#f1f8e9" />
		</linearGradient>
	</defs>
	<rect x="0" y="0" width="420" height="320" rx="28" fill="url(#sky)" />

	<g class="sun">
		<circle cx="350" cy="62" r="24" fill="#ffd54f" />
		{#each Array(8) as _, i (i)}
			<rect x="348" y="22" width="4" height="12" rx="2" fill="#ffca28" transform="rotate({i * 45} 350 62)" />
		{/each}
	</g>
	<g class="cloud c1" fill="#fff">
		<ellipse cx="80" cy="60" rx="34" ry="14" /><ellipse cx="100" cy="50" rx="22" ry="16" /><ellipse cx="66" cy="54" rx="16" ry="12" />
	</g>
	<g class="cloud c2" fill="#fff" opacity="0.85">
		<ellipse cx="230" cy="40" rx="26" ry="10" /><ellipse cx="244" cy="33" rx="16" ry="12" />
	</g>

	<path class="leaf l1" d="M40 130c18-14 40-10 46 4-18 10-36 10-46-4z" fill="#8bc34a" />
	<path class="leaf l2" d="M380 150c-16-12-36-8-40 4 16 9 32 9 40-4z" fill="#aed581" />

	<rect x="0" y="282" width="420" height="38" fill="#c5e1a5" />
	<rect x="0" y="278" width="420" height="8" fill="#aed581" />

	{#each [{ x: 22, c: '#7cb342', d: '#558b2f', t: 'ORGANIK', e: '🍌' }, { x: 122, c: '#1e88e5', d: '#1565c0', t: 'ANORGANIK', e: '🥤' }, { x: 222, c: '#e53935', d: '#b71c1c', t: 'B3', e: '🔋' }, { x: 322, c: '#9e9e9e', d: '#616161', t: 'RESIDU', e: '🧻' }] as b, i (b.t)}
		<g class="drop" style="animation-delay: {i * 1.5}s">
			<text x={b.x + 38} y="150" font-size="30" text-anchor="middle">{b.e}</text>
		</g>
		<g class="bin" style="animation-delay: {i * 1.5 + 1.1}s; transform-origin: {b.x + 38}px 282px">
			<path d="M{b.x + 6} 196 h64 l-6 86 h-52 z" fill={b.c} />
			<rect x={b.x} y="184" width="76" height="14" rx="5" fill={b.d} />
			<rect x={b.x + 28} y="177" width="20" height="8" rx="3" fill={b.d} />
			<text x={b.x + 38} y="246" font-size={b.t.length > 7 ? 8 : 10} font-weight="800" fill="#fff" text-anchor="middle" font-family="system-ui, sans-serif">{b.t}</text>
			<path d="M{b.x + 31} 258 l7-8 7 8 m-14 0 h14" stroke="#fff" stroke-width="2" fill="none" opacity="0.8" />
		</g>
	{/each}
</svg>

<style>
	svg { width: 100%; height: auto; display: block; filter: drop-shadow(0 12px 24px rgb(51 105 30 / 0.18)); }
	.sun { transform-origin: 350px 62px; animation: spin 24s linear infinite; }
	.cloud { animation: drift 14s ease-in-out infinite alternate; }
	.c2 { animation-duration: 10s; animation-direction: alternate-reverse; }
	.leaf { animation: float 5s ease-in-out infinite; transform-box: fill-box; transform-origin: center; }
	.l2 { animation-delay: -2s; }
	.drop { animation: drop 6s ease-in infinite; opacity: 0; }
	.bin { animation: bump 6s ease-out infinite; transform-box: view-box; }
	@keyframes spin { to { transform: rotate(360deg); } }
	@keyframes drift { from { transform: translateX(-12px); } to { transform: translateX(18px); } }
	@keyframes float { 0%, 100% { transform: translateY(0) rotate(0); } 50% { transform: translateY(-10px) rotate(12deg); } }
	@keyframes drop {
		0% { transform: translateY(-90px); opacity: 0; }
		6% { opacity: 1; }
		18% { transform: translateY(40px); opacity: 1; }
		22% { transform: translateY(50px); opacity: 0; }
		100% { transform: translateY(50px); opacity: 0; }
	}
	@keyframes bump {
		0%, 100% { transform: scale(1, 1); }
		3% { transform: scale(1.06, 0.94); }
		7% { transform: scale(0.98, 1.03); }
		10% { transform: scale(1, 1); }
	}
</style>
