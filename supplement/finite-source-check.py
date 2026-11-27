"""Check signed equal-time covariances from finite source distances."""

import numpy as np
from numpy.polynomial.legendre import leggauss


LINKS = (
    (0, 0.01, 0.02),
    (0, 1, 2),
    (0.7, 1, 1),
    (0.7, 1, 2),
    (np.pi / 2, 1, 1),
    (0.7, 0.005, 0.005),
    (0.7, 100, 100),
)

LINK_REFERENCE = np.array([
    0.000666704760, 0.087507188149, -0.036536184426, -0.003234973441,
    -0.058842423504, -0.000198291271, -0.002124812077,
])


def finite_phase(argument):
    """i(1-exp(-ix))/x with its removable x=0 limit."""
    return -np.exp(-0.5j * argument) * np.sinc(argument / (2 * np.pi))


def propagation_grid(order):
    """Grid for the direction q towards the incident wave, not its propagation."""
    mu, weights = leggauss(order)
    phi = np.arange(2 * order) * np.pi / order
    mu, phi = np.meshgrid(mu, phi, indexing="ij")
    sin_theta = np.sqrt(1 - mu**2)
    q = np.stack((sin_theta * np.cos(phi), sin_theta * np.sin(phi), mu), axis=-1)
    theta = np.stack((mu * np.cos(phi), mu * np.sin(phi), -sin_theta), axis=-1)
    phi = np.stack((-np.sin(phi), np.cos(phi), np.zeros_like(phi)), axis=-1)
    return q, theta, phi, weights


def tangent_response(source, distance, q, theta, phi):
    """Luminal version of Mihaylov et al. Eq. (3), projected into the tangent plane."""
    mu = q @ source
    denominator = 1 - mu
    phase = 0 if distance is None else finite_phase(distance * denominator)
    q_tangent = q - mu[..., None] * source

    def respond(h_n):
        h_nn = h_n @ source
        ratio = np.divide(h_nn, 2 * denominator,
                          out=np.zeros_like(h_nn), where=denominator != 0)
        # If q is exactly parallel to n, the tensor response is zero by transversality.
        return -(np.asarray((1 + phase) * ratio)[..., None] * q_tangent
                 + np.broadcast_to(0.5 + phase, mu.shape)[..., None]
                 * (h_n - h_nn[..., None] * source))

    theta_n, phi_n = theta @ source, phi @ source
    plus_n = theta * theta_n[..., None] - phi * phi_n[..., None]
    cross_n = theta * phi_n[..., None] + phi * theta_n[..., None]
    return respond(plus_n), respond(cross_n)


def link_gain(theta, distance_a, distance_b, grid):
    """Signed covariance of one pair of tangent measurements at a common time."""
    q, local_theta, local_phi, weights = grid
    a = np.array([0., 0., 1.])
    b = np.array([np.sin(theta), 0, np.cos(theta)])
    tangent_a, tangent_b = np.eye(3)[:2]
    plus_a, cross_a = tangent_response(a, distance_a, q, local_theta, local_phi)
    plus_b, cross_b = tangent_response(b, distance_b, q, local_theta, local_phi)
    product = (plus_a @ tangent_a) * (cross_b @ tangent_b).conj()
    product -= (cross_a @ tangent_a) * (plus_b @ tangent_b).conj()
    # Angular mean with the polarization and real-projection factors of 1/2 removed.
    return weights @ np.mean((1j * product).real, axis=-1) / 2


def check_links():
    for order in (32, 64, 128):
        grid = propagation_grid(order)
        gains = np.array([link_gain(*link, grid) for link in LINKS])
        for (angle, first, second), gain in zip(LINKS, gains):
            print(f"{order:3d} theta={angle:.9f}, d=({first:g},{second:g}), "
                  f"link gain={gain:+.12f}")
        assert link_gain(0.7, None, None, grid) == 0
        if order == 64:
            previous = gains
    np.testing.assert_allclose(gains, previous, atol=1e-8, rtol=0)
    np.testing.assert_allclose(gains, LINK_REFERENCE, atol=1e-9, rtol=0)
    print("Common-time Earth link gain = 0")


def shell_real_eb(distance):
    """Real orthonormal EB covariance per mode per V on an unmasked shell."""
    mu, weights = leggauss(80)
    phase = 0 if distance is None else finite_phase(distance * (1 + mu))
    theta_factor = (1 + (1 + mu) * phase) / 2
    phi_factor = 0.5 + phase
    electric = weights @ ((1 - mu**2) * (mu * theta_factor + phi_factor))
    magnetic = weights @ ((1 - mu**2) * (theta_factor + mu * phi_factor))
    # The pole projections and isotropic average give this analytic EB coefficient.
    analytic_eb = 1j * np.pi**2 / 2 * electric * np.conj(magnetic)
    return analytic_eb.real / 2


def check_shells():
    assert shell_real_eb(None) == 0
    np.testing.assert_allclose(shell_real_eb(1e-3) / 1e-3,
                               -8 * np.pi**2 / 75, rtol=2e-6)
    np.testing.assert_allclose(shell_real_eb(0.5), -0.510959074, atol=1e-9, rtol=0)
    for distance in (None, 1e-3, 0.5):
        response = shell_real_eb(distance)
        print(f"shell d={distance}, real EB/V per mode={response:+.12f}, "
              f"real all-m trace/V={5 * response:+.12f}")


if __name__ == "__main__":
    check_links()
    check_shells()
    print("All finite-source checks passed.")
