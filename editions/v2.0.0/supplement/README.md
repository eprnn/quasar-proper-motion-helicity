# Reproduction supplement

This supplement accompanies *Can a single quasar proper-motion map measure gravitational-wave handedness?* It uses analytic responses, Gaussian samples and synthetic sightlines. There are no observational inputs.

## Run both scripts

Use Python 3 with NumPy. Both commands run from this directory or from any directory containing a copy of the scripts. The scripts use no network, write no output files and exit with an error if an assertion fails. The results below were checked with Python 3.14.10 and NumPy 2.5.5.

    python3 replay.py
    python3 finite-source-check.py

On systems that use OpenBLAS, setting OPENBLAS_NUM_THREADS=1 can reduce overhead.

## Angular and temporal results

The replay follows the Comment's propagation convention $e^{-2\pi ift}$ with the real field given by the real part of the analytic field. It uses $P_{SS'}=\langle h_S^*h_{S'}\rangle$, $P_{\times+}=iV/2$, and Liang et al.'s local polarization tensors $e^+=\hat\phi\hat\phi-\hat\theta\hat\theta$ and $e^\times=\hat\phi\hat\theta+\hat\theta\hat\phi$. The toroidal VSH is $-\hat n\times$ the spheroidal VSH. The basis is orthonormal, with the positive-$m$ real-coordinate columns $\sqrt2\Re R_{\ell m}$ and $-\sqrt2\Im R_{\ell m}$. The five quadrupole coordinates are $0,1_\mathrm{Re},1_\mathrm{Im},2_\mathrm{Re},2_\mathrm{Im}$. [Liang et al., Eq. (7)](https://arxiv.org/html/2309.16666), [Mignard and Klioner, §§2–3](https://arxiv.org/abs/1207.0025), [Jaraba et al., 2023, §2](https://doi.org/10.1093/mnras/stad2141)

- **Printed conversion.** Converting $H_0/h_{70}=70\,\mathrm{km\,s^{-1}\,Mpc^{-1}}$ into microarcseconds per Julian year gives $14.766466860$. The numerical coefficient $3/(5\pi[H_0/h_{70}]^2)=0.000875887216$ rounds to $0.000876$, in the reciprocal squared proper-motion unit of Eq. (3.3). This calculation reproduces the paper's numerical factor. The response check below tests the signed interpretation separately. [Jaraba et al., 2025, Eqs. (2.17) and (3.3)](https://doi.org/10.1088/1475-7516/2025/08/057)
- **Analytic coefficient.** Direct projection of the two real polarizations of a plane propagating along $+\hat z$ uses 12 Gauss–Legendre nodes in $\cos\theta$ and 32 azimuths. The isotropic all-$m$ analytic trace per unit $\Im\mathcal A_{\times+}$ is $20\pi^2/9=21.932454224643$. The angular integration here uses $d\Omega$, with total $4\pi$.
- **Rotation.** For $E_2=1$ and $B_2=i$ with their negative-$m$ reality partners, the real trace is zero. The fixed positive-$m$ statistic is $-2$ in the original coordinates, $+2$ after a passive half-turn about $x$, and zero after a passive quarter-turn about $y$. The statistic with its quadratic form carried along with the frame is $-2$ in all three cases. The script checks these examples to absolute tolerance $10^{-12}$.
- **Finite secants.** For span $T=1/(4f)$ the slope gain has squared modulus $(2\sin(\pi f T)/T)^2=32f^2$. At $f=1$, unit analytic auto-power and $V/I=+1$, the one-mode cross-covariance $\mathbb E[e(0)b(T)]$ is $-16$ and the ordered statistic $L=[e(T)^\mathsf T b(0)-e(0)^\mathsf T b(T)]/5$ has mean $+32$. Reversing either the source helicity or the lag reverses both values. At zero helicity or zero lag both values are zero. The closed-form checks use absolute tolerance $10^{-12}$.
- **Sampled laws.** The endpoint replay uses 80,000 sets of five proper complex coefficient pairs, with NumPy generator seed 18085. At $V/I=+1,0,-1$ the real-map values of the characteristic function of $S$ at $u=1$ are approximately $0.640530$, $0.636556$, $0.640530$. The analytic target is $0.64$ in all three cases. The normalized lag means are approximately $+0.999970$, $+0.000859$, $-0.999970$, with target means $+1,0,-1$. Their corresponding variances are approximately $0.200982$, $0.100502$, $0.200982$, against targets $0.2,0.1,0.2$. The sampled moment and characteristic-function checks use absolute tolerance $0.01$. The endpoints also recover the analytic map up to the phase of the slope transfer.

## Synthetic 22-source fit

The sources are the 22 rows of a standard-normal draw with seed 217, each normalized to unit length. Two orthonormal tangent channels per sightline yield 44 rows of a real, rank-16 design matrix. The fit uses six joint dipole coordinates and ten quadrupole coordinates, with equal weights. Discretely sampled sightlines supply the angular mask. In the staggered run, both channels of a source whose Cartesian $x>0.1$ receive a centre offset of one quarter cycle. Reversing the offsets conjugates their temporal transfer. Source directions, tangents, timing assignments, incident wave directions and the statistic's quadratic form are carried together in the coordinate-rotation control.

The integral uses $N$ Gauss–Legendre nodes in $\cos\theta$ and $2N$ azimuths, with the operator evaluated on $N=32,64,128$. Use the angular mean $d\Omega/(4\pi)$ and remove the common slope gain and the two factors of $1/2$ in the polarization covariance and real projection. In these response units, $C_I$ and $C_V$ are the derivatives of the fitted real covariance with respect to intensity and circular polarization. The derivatives below contract their upper-right $EB$ blocks against the matrix $A$ of the Comment.

    N=128          d E[S]/dI      d E[S]/dV      Frobenius norm of C_V
    Common         +0.018061274   +0.000000000   0.000000000
    Staggered      +0.075869472   -0.059754909   0.154405787
    Reversed       +0.075869472   +0.059754909   0.154405787

The quadrupole means converge within $3\times10^{-6}$ between the finest two grids. The script checks the Comment's five-decimal rounding within $5\times10^{-6}$, exact zero for the full common-centre $C_V$, and the rotated and reversed covariance identities to absolute tolerance $10^{-12}$. It checks positive semidefiniteness for $V/I=+1,0,-1$ allowing $10^{-12}$ for roundoff. The nonzero common-centre intensity slope is leakage into the statistic. The nonzero staggered helicity slope is a calibrated response of this synthetic survey.

## Finite source distances

Here $d=2\pi f r/c$ and $\hat q$ points toward the incident wave, so $\hat q=-\hat k$ when $\hat k$ is its propagation direction. The phase in the luminal response is $i[1-\exp(-ix)]/x$ with $x=d(1-\hat q\cdot\hat n)$. Its value at zero is $-1$. For each link take $\hat n_a=\hat z$ and $\hat n_b=(\sin\Theta,0,\cos\Theta)$, with measured tangent components $\hat x$ at $a$ and $\hat y$ at $b$. All readouts are at the same time. The local transverse basis at $\hat q$ is obtained from the incident-direction polar angles. Relative to the replay’s convention at $\hat k$, both polarization tensors reverse together, leaving the polarization covariance unchanged. If $R_{a+}$ denotes the plus response of the tangent component at $a$ and likewise for the other entries, the printed signed covariance gain is the angular mean of
$$
\Re\left[i(R_{a+}R_{b\times}^*-R_{a\times}R_{b+}^*)\right].
$$
As in the 22-source table, this excludes the common polarization and real-projection factors of $1/2$. [Mihaylov et al., Eqs. (2)–(5) and Appendix A](https://arxiv.org/html/1911.10356)

    N=128  Separation (rad)    (d_a, d_b)         Signed link gain
           0                  (0.01, 0.02)       +0.000666704760
           0                  (1, 2)             +0.087507188149
           0.7                (1, 1)             -0.036536184426
           0.7                (1, 2)             -0.003234973441
           pi/2               (1, 1)             -0.058842423504
           0.7                (0.005, 0.005)     -0.000198291271
           0.7                (100, 100)         -0.002124812077

The last link is most sensitive to angular resolution. Its $N=32$ value is about $-0.002340274421$. The script compares the $N=64$ and $128$ grids at absolute tolerance $10^{-8}$ and the reference $N=128$ values at $10^{-9}$. Dropping the finite-distance term gives exactly zero signed covariance.

For the all-sky shell, the same response yields different complex electric and magnetic transfers. With $\mu=\hat k\cdot\hat n$ and $F=i[1-\exp(-id(1+\mu))]/[d(1+\mu)]$, set $u=[1+(1+\mu)F]/2$ and $w=1/2+F$. The $\ell=2$ polar integrals are $A_d=\int_{-1}^1(1-\mu^2)(\mu u+w)\,d\mu$ and $B_d=\int_{-1}^1(1-\mu^2)(u+\mu w)\,d\mu$. The analytic covariance per orthonormal mode per $V$ is $i(\pi^2/2)A_d B_d^*$. This shell calculation uses the $d\Omega$ normalization for the analytic sky, keeps the real-projection factor $1/2$ and has unit squared slope gain. It uses 80 Gauss–Legendre nodes. The common-time real all-$m$ trace per $V$ is $-2.554795371095$ at $d=0.5$ and zero in the Earth-term limit. The small-$d$ real covariance per mode per $V$ approaches $-8\pi^2d/75$, checked at $d=0.001$ with relative tolerance $2\times10^{-6}$. The EB block is proportional to the identity in the isotropic shell, so the contraction with $A$ is zero. The link and shell checks describe possible transfer mechanisms. Neither computes a response or a helicity bound for an observational catalogue.
