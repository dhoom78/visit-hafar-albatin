// Admin dashboard layout: shared navigation and page frame.
import {useEffect, useState} from "react";
import {NavLink, Outlet, useNavigate} from "react-router-dom";

import {getCurrentUser, listenToAuthState, logout} from "../firebase/auth";

const navItems = [
  {to: "/admin/places", label: "Places", end: true},
  {to: "/admin/places/new", label: "Add Place"},
  {
    to: "/admin/places/google-import",
    label: "Import from Google",
    primary: true,
  },
];

export function AdminLayout() {
  const navigate = useNavigate();
  const [email, setEmail] = useState<string | null>(getCurrentUser()?.email ?? null);

  useEffect(() => {
    return listenToAuthState((user) => setEmail(user?.email ?? null));
  }, []);

  async function handleLogout() {
    await logout();
    navigate("/admin/login", {replace: true});
  }

  return (
    <div className="admin-shell">
      <aside className="sidebar">
        <div className="sidebar-brand">
          <span className="app-mark" aria-hidden="true">VH</span>
          <div>
            <h1>Visit Hafr</h1>
            <small>Admin</small>
          </div>
        </div>
        <nav>
          {navItems.map((item) => (
            <NavLink
              className={item.primary ? "primary-nav-link" : undefined}
              key={item.to}
              to={item.to}
              end={item.end}
            >
              <span>{item.label}</span>
            </NavLink>
          ))}
        </nav>
        <div className="sidebar-footer">
          <div className="sidebar-user">
            <small>Signed in as</small>
            <p>{email ?? "—"}</p>
            <button className="ghost-button" onClick={handleLogout}>
              Sign out
            </button>
          </div>
        </div>
      </aside>
      <main className="admin-content">
        <Outlet />
      </main>
    </div>
  );
}
