"""Reproduce the angular, timing and 22-source calculations in the Comment."""

import numpy as np
from numpy.polynomial.legendre import leggauss


PI = np.pi
ANALYSER = np.zeros((5, 5))
ANALYSER[1, 2] = ANALYSER[3, 4] = -1
ANALYSER[2, 1] = ANALYSER[4, 3] = 1


def tesseral_rotation(rotation):
    """Represent a passive Cartesian rotation in the ordered quadrupole basis."""
    basis = np.zeros((5, 3, 3))
    basis[0] = np.diag([-1, -1, 2]) / np.sqrt(6)
    basis[1, 0, 2] = basis[1, 2, 0] = -1 / np.sqrt(2)
    basis[2, 1, 2] = basis[2, 2, 1] = 1 / np.sqrt(2)
    basis[3] = np.diag([1, -1, 0]) / np.sqrt(2)
    basis[4, 0, 1] = basis[4, 1, 0] = -1 / np.sqrt(2)
    return np.einsum("iab,jab->ij", basis, rotation.T @ basis @ rotation)


HALF_TURN_X = np.diag([1, -1, -1])
QUARTER_TURN_Y = np.array([[0, 0, 1], [0, 1, 0], [-1, 0, 0]])


def frame_test():
    """Use the real sky with E_2=1 and B_2=i and their reality partners."""
    electric = np.sqrt(2) * np.array([0, 0, 0, 1, 0])
    magnetic = np.sqrt(2) * np.array([0, 0, 0, 0, 1])
    for label, rotation, fixed_score in (
        ("original", np.eye(3), -2),
        ("pi around x", HALF_TURN_X, 2),
        ("pi/2 around y", QUARTER_TURN_Y, 0),
    ):
        transform = tesseral_rotation(rotation)
        e, b = transform @ electric, transform @ magnetic
        transported = transform @ ANALYSER @ transform.T
        values = e @ b, e @ ANALYSER @ b, e @ transported @ b
        np.testing.assert_allclose(values, [0, fixed_score, -2], atol=1e-12)
        print(f"{label:14} real trace={values[0]:+.6f}, fixed S={values[1]:+.6f}, "
              f"transported S={values[2]:+.6f}")


def harmonic_columns(directions):
    """Orthonormal tangent VSH columns, ordered dipole E,B then quadrupole E,B."""
    x, y, z = directions.T
    xy = x + 1j * y
    ex, ey, ez = np.eye(3)
    grad_xy = ex + 1j * ey
    grad_dipole = (
        np.broadcast_to(np.sqrt(3 / (4 * PI)) * ez, directions.shape),
        np.broadcast_to(-np.sqrt(3 / (8 * PI)) * grad_xy, directions.shape),
    )
    grad_quadrupole = (
        np.sqrt(5 / (16 * PI)) * 6 * z[:, None] * ez,
        -np.sqrt(15 / (8 * PI)) * (z[:, None] * grad_xy + xy[:, None] * ez),
        2 * np.sqrt(15 / (32 * PI)) * xy[:, None] * grad_xy,
    )
    columns = []
    for ell, gradients in ((1, grad_dipole), (2, grad_quadrupole)):
        electric = []
        for m, gradient in enumerate(gradients):
            tangent = gradient - directions * np.sum(directions * gradient, axis=1)[:, None]
            tangent /= np.sqrt(ell * (ell + 1))
            if m == 0:
                electric.append(tangent.real)
            else:
                electric.extend((np.sqrt(2) * tangent.real, -np.sqrt(2) * tangent.imag))
        columns.extend(electric)
        columns.extend(-np.cross(directions, field) for field in electric)
    return np.stack(columns, axis=-1)


def analytic_anchor():
    """Recover the EB coefficient by direct projection of a +z plane wave."""
    cos_theta, weights = leggauss(12)
    azimuth = np.arange(32) * 2 * PI / 32
    theta, phi = np.meshgrid(np.arccos(cos_theta), azimuth, indexing="ij")
    directions = np.stack((np.sin(theta) * np.cos(phi), np.sin(theta) * np.sin(phi),
                           np.cos(theta)), axis=-1).reshape(-1, 3)
    area = np.repeat(weights, 32) * 2 * PI / 32
    basis = harmonic_columns(directions)[:, :, 6:]
    k = np.array([0., 0., 1.])
    # Liang Eq. (7), with local theta=x and phi=y for the pole wave.
    plus = np.diag([-1., 1., 0.])
    cross = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]])
    coefficients = []
    for tensor in (plus, cross):
        h_n = directions @ tensor
        h_nn = np.sum(directions * h_n, axis=1)
        response = (directions + k) * (h_nn / (2 * (1 + directions @ k)))[:, None] - h_n / 2
        np.testing.assert_allclose(np.sum(directions * response, axis=1), 0, atol=1e-12)
        coefficients.append(np.einsum("n,ni,nij->j", area, response, basis))
    (e_plus, b_plus), (e_cross, b_cross) = [np.split(c, 2) for c in coefficients]
    trace_factor = 4 * PI * (e_plus @ b_cross - e_cross @ b_plus)
    np.testing.assert_allclose(trace_factor, 20 * PI**2 / 9, rtol=1e-12, atol=1e-12)
    print(f"Analytic trace per imaginary A_cross-plus = {trace_factor:.12f}")


def published_conversion():
    """Derive the printed conversion from the paper's Hubble normalization."""
    seconds_per_year = 365.25 * 86400
    au_in_km = 149_597_870.7
    arcsec_per_radian = 648000 / PI
    mpc_in_km = 1e6 * arcsec_per_radian * au_in_km
    hubble = 70 / mpc_in_km * seconds_per_year * arcsec_per_radian * 1e6
    conversion = 3 / (5 * PI * hubble**2)
    np.testing.assert_allclose(conversion, 0.000876, atol=0.5e-6, rtol=0)
    print(f"H0/h70 = {hubble:.9f} microarcseconds/year, Eq. (3.3) multiplier "
          f"before rounding = {conversion:.12f}")


def finite_slopes():
    """Verify the finite gain, ordered covariance and sampled lag law."""
    frequency = 1.0
    span = 1 / (4 * frequency)
    gain = 2 * np.sin(PI * frequency * span) / span
    np.testing.assert_allclose(gain**2, 32 * frequency**2, rtol=1e-12)

    def slope(values, center):
        def positions(time):
            return (values * np.exp(-2j * PI * frequency * time)).real

        return (positions(center + span / 2) - positions(center - span / 2)) / span

    rng = np.random.default_rng(18085)

    def proper():
        count = 80_000
        return (rng.normal(size=(count, 5)) + 1j * rng.normal(size=(count, 5))) / np.sqrt(2)

    electric, independent = proper(), proper()
    for helicity in (1, 0, -1):
        covariance = np.array([[1, 1j * helicity], [-1j * helicity, 1]])
        for lag in (0, span, -span):
            cross = 0.5 * (gain**2 * np.exp(2j * PI * frequency * lag) * covariance).real
            signed = cross[1, 0] - cross[0, 1]
            expected = gain**2 * helicity * np.sin(2 * PI * frequency * lag)
            np.testing.assert_allclose(signed, expected, atol=1e-12, rtol=1e-12)
            print(f"V/I={helicity:+d}, lag={lag:+.2f}, Cov(E0,B_lag)={cross[0, 1]:+.6f}, "
                  f"mean L={signed:+.6f}")

        magnetic = -1j * helicity * electric + np.sqrt(1 - helicity**2) * independent
        e0, b0 = slope(electric, 0) / gain, slope(magnetic, 0) / gain
        e1, b1 = slope(electric, span) / gain, slope(magnetic, span) / gain
        e_minus, b_minus = slope(electric, -span) / gain, slope(magnetic, -span) / gain
        single_score = np.einsum("ni,ij,nj->n", e1, ANALYSER, b1)
        signed = np.mean(e1 * b0 - e0 * b1, axis=1)
        reversed = np.mean(e_minus * b0 - e0 * b_minus, axis=1)
        np.testing.assert_allclose(reversed, -signed, atol=1e-12)
        np.testing.assert_allclose(e0 + 1j * e1, -1j * electric, atol=1e-12)
        np.testing.assert_allclose(b0 + 1j * b1, -1j * magnetic, atol=1e-12)
        np.testing.assert_allclose(np.exp(1j * single_score).mean(), (1 + 0.25)**-2,
                                   atol=0.01, rtol=0)
        np.testing.assert_allclose([signed.mean(), signed.var()],
                                   [helicity, (1 + helicity**2) / 10], atol=0.01, rtol=0)
        if helicity:
            assert np.all(helicity * signed > 0)
        print(f"V/I={helicity:+d}, sampled CF(1)={np.cos(single_score).mean():.6f}, "
              f"L/gain^2 mean={signed.mean():+.6f}, variance={signed.var():.6f}")


def survey_geometry():
    """Fixed synthetic point sampling and two orthonormal tangents per source."""
    rng = np.random.default_rng(217)
    sources = rng.normal(size=(22, 3))
    sources /= np.linalg.norm(sources, axis=1, keepdims=True)
    azimuth = np.cross([0., 0., 1.], sources)
    azimuth /= np.linalg.norm(azimuth, axis=1, keepdims=True)
    tangents = np.stack((azimuth, np.cross(sources, azimuth)), axis=1).reshape(-1, 3)
    centers = 0.25 * np.repeat(sources[:, 0] > 0.1, 2)
    return np.repeat(sources, 2, axis=0), tangents, centers


def earth_response(directions, tangents, k, theta, phi):
    """Tangent Earth-term responses in the Liang polarization convention."""
    kn, kt = k @ directions.T, k @ tangents.T
    tn, pn = theta @ directions.T, phi @ directions.T
    tt, pt = theta @ tangents.T, phi @ tangents.T
    plus = kt * (pn**2 - tn**2) / (2 * (1 + kn)) - (pt * pn - tt * tn) / 2
    cross = kt * tn * pn / (1 + kn) - (tt * pn + pt * tn) / 2
    return plus, cross


def survey_covariances(order, rotation):
    """Fit the common, staggered and reversed slopes at each quadrature node."""
    directions, tangents, centers = survey_geometry()
    directions = directions @ rotation
    tangents = tangents @ rotation
    design = np.einsum("ni,nij->nj", tangents, harmonic_columns(directions))
    assert np.linalg.matrix_rank(design) == 16
    fit = np.linalg.pinv(design)[6:]
    phase = np.exp(-2j * PI * centers)
    windows = (np.ones_like(phase), phase, phase.conj())
    covariances = np.zeros((3, 2, 10, 10))

    cos_theta, weights = leggauss(order)
    azimuth = np.arange(2 * order) * PI / order
    cos_phi, sin_phi = np.cos(azimuth), np.sin(azimuth)
    for z, weight in zip(cos_theta, weights):
        sin_theta = np.sqrt(1 - z*z)
        k = np.column_stack((sin_theta * cos_phi, sin_theta * sin_phi, np.full_like(azimuth, z)))
        theta = np.column_stack((z * cos_phi, z * sin_phi, np.full_like(azimuth, -sin_theta)))
        phi = np.column_stack((-sin_phi, cos_phi, np.zeros_like(azimuth)))
        plus, cross = earth_response(directions, tangents, k @ rotation,
                                    theta @ rotation, phi @ rotation)
        for index, window in enumerate(windows):
            a, b = (plus * window) @ fit.T, (cross * window) @ fit.T
            intensity = (a.T @ a.conj() + b.T @ b.conj()).real
            mixed = a.T @ b.conj()
            helicity = (1j * (mixed - mixed.conj().T)).real
            covariances[index] += weight * np.stack((intensity, helicity)) / (4 * order)
    return covariances


def score_responses(covariances, analyser):
    return np.sum(covariances[..., :5, 5:] * analyser, axis=(-2, -1))


def synthetic_fit():
    previous = None
    for order in (32, 64, 128):
        cov = survey_covariances(order, np.eye(3))
        slopes = score_responses(cov, ANALYSER)
        np.testing.assert_array_equal(cov[0, 1], 0)
        np.testing.assert_allclose(cov[1, 0], cov[2, 0], atol=1e-12)
        np.testing.assert_allclose(cov[1, 1], -cov[2, 1], atol=1e-12)
        for name, (intensity, helicity), (s_i, s_v) in zip(
            ("common", "staggered", "reversed"), cov, slopes
        ):
            for sign in (1, 0, -1):
                assert np.linalg.eigvalsh(intensity + sign * helicity).min() >= -1e-12
            print(f"{order:3d} {name:9} ||C_V||={np.linalg.norm(helicity):.9f}, "
                  f"d<E[S]>/dI={s_i:+.9f}, d<E[S]>/dV={s_v:+.9f}")
        if order == 128:
            np.testing.assert_allclose(slopes, previous, atol=3e-6, rtol=0)
        previous = slopes

    expected = [[0.01806, 0], [0.07587, -0.05975], [0.07587, 0.05975]]
    np.testing.assert_allclose(slopes, expected, atol=0.5e-5, rtol=0)
    for name, rotation in (("pi around x", HALF_TURN_X), ("pi/2 around y", QUARTER_TURN_Y)):
        rotated_cov = survey_covariances(128, rotation)
        transform = tesseral_rotation(rotation)
        both_modes = np.kron(np.eye(2), transform)
        np.testing.assert_allclose(rotated_cov, both_modes @ cov @ both_modes.T, atol=1e-12)
        transported = transform @ ANALYSER @ transform.T
        rotated_slopes = score_responses(rotated_cov, transported)
        np.testing.assert_allclose(rotated_slopes, slopes, atol=1e-12)
        print(f"Survey rotated {name}, transported staggered slopes "
              f"{rotated_slopes[1, 0]:+.9f}, {rotated_slopes[1, 1]:+.9f}")


if __name__ == "__main__":
    published_conversion()
    analytic_anchor()
    frame_test()
    finite_slopes()
    synthetic_fit()
    print("All angular, timing and survey checks passed.")
