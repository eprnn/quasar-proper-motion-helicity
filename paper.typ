#set document(title: "Can a single quasar proper-motion map measure gravitational-wave handedness?", author: "Erno Pirinen")
#set text(font: "Noto Serif", size: 10pt, fill: rgb("#18222c"), lang: "en")
#set par(justify: true, leading: 0.49em, spacing: 0.72em)
#set page(
  paper: "a4",
  margin: (top: 20mm, bottom: 19mm, x: 22mm),
  footer: context [
    #line(length: 100%, stroke: 0.4pt + rgb("#c8d0d6"))
    #v(3pt)
    #text(font: "Noto Sans", size: 8pt, fill: rgb("#525c66"))[
      Erno Pirinen · Technical comment · v1.0 #h(1fr) #counter(page).display("1")
    ]
  ],
)
#show math.equation: set text(font: "DejaVu Math TeX Gyre", size: 10.4pt)
#set math.equation(numbering: "(1)")
#let ink = rgb("#244459")
#let note(body) = text(font: "Noto Sans", size: 8.3pt, weight: "semibold", fill: ink, body)
#let section(body) = block(above: 0.86em, below: 0.44em)[
  #text(font: "Noto Sans", size: 11pt, weight: "bold", fill: ink, body)
]
#let ref(label, url) = link(url)[#text(fill: ink)[[#label]]]
#let r1 = ref("1", "https://doi.org/10.1088/1475-7516/2025/08/057")
#let r2 = ref("2", "https://doi.org/10.1093/mnras/stad2141")
#let r3 = ref("3", "https://inspirehep.net/files/c3555f9c5f31432840436b83df3a736f")
#let r4 = ref("4", "https://doi.org/10.1103/PhysRevD.109.083028")
#let r5 = ref("5", "https://doi.org/10.1103/PhysRevD.110.063547")
#let r6 = ref("6", "https://doi.org/10.1088/1475-7516/2024/05/030")
#let r7 = ref("7", "https://arxiv.org/abs/1911.10356")
#let refs(label, title) = block(
  inset: (left: 1.45em),
  above: 0pt,
  below: 3pt,
)[#h(-1.45em)#label#h(0.38em)#title]

#note[TECHNICAL COMMENT · AI-GENERATED PREPRINT · 27 NOVEMBER 2026]
#v(6pt)
#block(below: 7pt)[
  #set par(justify: false, leading: 0.34em)
  #text(size: 21.5pt, weight: "bold", tracking: -0.19pt)[
    Can a single quasar proper-motion map#linebreak()
    measure gravitational-wave handedness?
  ]
]
#text(font: "Noto Sans", size: 11pt, weight: "semibold")[Erno Pirinen]
#v(5pt)
#line(length: 100%, stroke: 0.55pt + rgb("#a5b4bf"))
#v(4pt)
#block(inset: (top: 2pt, bottom: 2pt))[
  *Abstract.* In the distant-source model with a common temporal filter, a single real proper-motion map has the same Gaussian law for every circular polarization at fixed intensity. The imaginary quadrupole product used in the published conversion is an angular statistic that depends on the chosen pole. Two correctly timed maps give a statistic with a signed helicity response. Unequal observing windows and finite source distances can also carry sign information, which makes calibration specific to the survey.
]

#section[The real catalogue statistic]
Jaraba et al. use a single proper-motion map per catalogue to report signed intervals on the isotropic Stokes parameter $V$. Their Eq. (3.3) rescales a positive-$m$ quadrupole product by $0.000876 / (mu upright("as") thin upright("yr")^(-1))^2$ to obtain dimensionless $h_(70)^2 Omega_V$, where $H_0 = 70 h_(70) thin upright("km") thin upright("s")^(-1) thin upright("Mpc")^(-1)$. We use the documented orthonormal harmonics, with the gradient divided by $sqrt(ell(ell+1))$ and magnetic mode $bold(T)=-hat(n) times bold(S)$. The first author’s thesis explicitly links this basis to the dipole-plus-quadrupole fit. #r1 #r2 #r3

For either $X=E$ or $B$, reality of the spatial map imposes $X_(-m)=(-1)^m X_m^*$. The contributions at $m$ and $-m$ to the angular trace $sum_(m=-2)^2 E_m B_m^*$ are conjugates, so its imaginary part vanishes in every realization. Equation (3.3) uses
$ S = 2 sum_(m=1)^2 op("Im")(E_m B_m^*) = bold(e)^top A bold(b),
  quad A=0 ⊕ mat(0,-1;1,0) ⊕ mat(0,-1;1,0), $
where $bold(e)=(E_0,sqrt(2) op("Re") E_1,sqrt(2) op("Im") E_1,sqrt(2) op("Re") E_2,sqrt(2) op("Im") E_2)$ and $bold(b)$ is defined in the same way. For a sky with $E_2=1$, $B_2=i$ in a common motion unit and only their reality partners present, the displayed recipe changes from $-2$ to $+2$ under a half-turn of the pole. A physical analyser carried with the survey retains its value. Calibrating such an analyser requires its own response to $V$.

#section[The full one-map distribution at fixed intensity]
Take a stationary, isotropic, proper Gaussian tensor background in a single positive-frequency bin. Write the analytic quadrupole responses as $cal(E),cal(B)$ in the real five-mode angular basis. In the distant-source model at fixed intensity the auto-covariances are $p_E bold(I)_5$ and $p_B bold(I)_5$ and $⟨cal(E) cal(B)^dagger⟩=i v bold(I)_5$, with $v$ in angle squared. Use $e^(-i omega t)$ and $P_(S S′)=⟨h_S^* h_(S′)⟩$, so $P_(times +)=i V/2$. In the pure $V>0$ case, $h_times=-i h_+$. For a wave along $+hat(z)$, the Earth response with Liang et al.’s Eq. (7) conventions, $e_+=hat(phi) hat(phi)-hat(theta) hat(theta)$ and $e_times=hat(phi) hat(theta)+hat(theta) hat(phi)$, gives $delta n_phi=i delta n_theta$. With $bold(T)=-hat(n) times bold(S)$ this gives $cal(B)_m=-i cal(E)_m$, hence $v>0$. Reversing the relative plus/cross sign or the magnetic basis sign reverses the signed read and leaves the null unchanged. #r1 #r4

With an identical complex slope response $W$ for every component, the observed real vectors are $bold(e)=op("Re")(W cal(E))$ and $bold(b)=op("Re")(W cal(B))$. Their cross-covariance is
$ op("Cov")(bold(e),bold(b)) = (1/2) op("Re")(|W|^2 i v) bold(I)_5 = 0. $
The full ten-dimensional joint law is a centred Gaussian with covariance $upright("diag")(s_E^2 bold(I)_5,s_B^2 bold(I)_5)$ and $s_X^2=|W|^2 p_X/2$. It is identical for either pure handedness and for an unpolarized background. For example, the characteristic function of $S$ is $(1+s_E^2 s_B^2 u^2)^(-2)$ at every $V$. The null holds for the full real signal before any harmonic fit. For each GW direction the Earth response matrix $R$ is real, so the input covariance contribution is $|W|^2 R op("Re")(P^top) R^top/2$. The $V$ term is purely imaginary in $P^top$ and drops out. Adding stationary, independent bins with a common $W(f)$ across components in each bin preserves this equality at fixed $I(f)$. A sky mask and joint dipole nuisance fit with fixed, helicity-independent noise preserve equality of the input laws. A bound on $I$ can still limit $|V|$ through $|V| <= I$. #r4 #r5

#pagebreak()
#note[QUASAR PROPER MOTIONS AND GRAVITATIONAL-WAVE HANDEDNESS]
#section[A finite measurement that recovers the sign]
For a specified frequency $f=omega/(2 pi)$ in inverse time, take two secants of the same sky, each of span $T$, centred at $0$ and $Delta$. The slope transfer at centre $t$ is $W_t=-2 i sin(pi f T)e^(-2 pi i f t)/T$. For a single tesseral mode,
$ ⟨ e(0)b(Delta) ⟩ = -(1/2)|W_0|^2 v sin(2 pi f Delta). $
With $T=Delta=1/(4 f)$, three dated position maps suffice for both secants. Define the angularly invariant statistic
$ L = (bold(e)(Delta)^top bold(b)(0)-bold(e)(0)^top bold(b)(Delta))/5
  comma quad ⟨ L ⟩=32 f^2 v. $
Both $L$ and its expectation have units of angle squared per time squared. Reversing the order of the centres reverses the mean. Zero helicity and independent sky realizations give zero mean, and the shared position correlates the measurement noise. Çalışkan et al. give an explicit frequency-binned $V$ estimator in Eqs. (2.19), (2.20) and (3.1). The zero-lag and opposite-lag cases distinguish that temporal response from a spatial $m$ selection. #r6

#section[Where a particular catalogue can retain information]
Unequal observing windows and the propagation phase at a finite source distance can carry relative phase into fitted slopes. For a concrete synthetic test, a masked survey of 22 sources supplies 44 tangent components to a full-rank, real dipole-plus-quadrupole fit. Use equal-amplitude windows in the distant-source response. With a common centre, the derivative of the whole covariance with respect to $V$ is zero. Stagger the centres on one side of a fixed plane by a quarter-period. At the finest angular integration, the slopes of $⟨ S ⟩$ with respect to $(I,V)$ are $(+0.07587,-0.05975)$, compared with $(+0.01806,0)$ at common times. These are synthetic response units, with the common real-projection and polarization prefactors divided out. Time-reversing the offsets flips the helicity slope and preserves the intensity slope. Carrying the survey and its analyser together under a rotation preserves both. The same score can respond to intensity and helicity.

A finite source distance introduces complex direction-dependent response factors even at a common time. An isotropic finite-distance shell can have a real scalar $E B$ trace. An incomplete survey can mix responses into the oriented statistic $S$. These mechanisms make a signed response possible in a real catalogue. For a fiducial light-travel distance of 1 Gpc and frequencies of 1–10 nHz, the phase scale $2 pi f D/c$ is about $6.5 times 10^8$ to $6.5 times 10^9$. Finite-distance terms proportional to its inverse are correspondingly small. An actual catalogue response still requires its angular and temporal transfer. Its magnitude and sign would depend on source distances, scan times and directions, weights, the attitude solution and the fit. #r7

#section[Implication for Table 1]
For the stationary, isotropic distant-source response with common filtering, the signed conversion in Eq. (3.3) has zero helicity response. Jaraba et al.’s procedure transforms existing catalogue posteriors with an angular product and a scalar frequency conversion. Table 1 therefore lacks a demonstrated calibration to signed $V$. A catalogue-specific calibration would need the relevant transfer and covariance, with opposite-helicity and intensity-only injections passed through the same fit. That would decide whether the actual observing windows preserve usable sign information. The calculations here use analytic and synthetic inputs. We infer no new sky bound. #r1 #r2

#v(3pt)
#text(size: 8.25pt)[*Contributions and reproducibility.* Erno Pirinen directed the research and is the responsible human author. Astra (Codex) led the analysis and drafted the text. Opus (Claude Code) and Neon (Antigravity) challenged the inference and checked the conventions. AI agents performed the derivations and synthetic checks. External specialist review is pending. #link("https://github.com/eprnn/quasar-proper-motion-helicity")[Code, proof and replay instructions].]

#section[References]
#block[
  #set text(size: 8.05pt)
  #set par(justify: false, leading: 0.40em)
  #refs(r1, [Jaraba et al., *JCAP* 08 (2025) 057. Eqs. (2.14)-(2.17), (3.2)-(3.3), Table 1.])
  #refs(r2, [Jaraba et al., *MNRAS* 524, 3609 (2023). Section 2 and Eqs. (5)-(12).])
  #refs(r3, [S. Jaraba Gómez, PhD thesis, Universidad Autónoma de Madrid (2024). §§8.7.2, 10.2.2.])
  #refs(r4, [Liang et al., *Phys. Rev. D* 109, 083028 (2024). Distant-source astrometric response.])
  #refs(r5, [Inomata et al., *Phys. Rev. D* 110, 063547 (2024). Frequency-resolved polarized correlations.])
  #refs(r6, [Çalışkan et al., *JCAP* 05 (2024) 030. Explicit frequency-binned helicity estimator.])
  #refs(r7, [Mihaylov et al., arXiv:1911.10356. Finite-distance response and real time series, Eqs. (3), (6).])
]
