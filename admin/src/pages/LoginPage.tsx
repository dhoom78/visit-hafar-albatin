// Admin page: secure sign-in screen.
import {FormEvent, useState} from "react";
import {useNavigate} from "react-router-dom";
import {FirebaseError} from "@firebase/app";

import {isCurrentUserAdmin, loginWithEmailPassword} from "../firebase/auth";

export function LoginPage() {
  const navigate = useNavigate();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [isSubmitting, setIsSubmitting] = useState(false);

  async function handleSubmit(event: FormEvent) {
    event.preventDefault();
    setError("");
    setIsSubmitting(true);

    try {
      const credential = await loginWithEmailPassword(email, password);
      const isAdmin = await isCurrentUserAdmin(credential.user);
      if (!isAdmin) {
        setError("This account does not have active admin access.");
        return;
      }
      navigate("/admin/places", {replace: true});
    } catch (loginError) {
      setError(friendlyAuthError(loginError));
    } finally {
      setIsSubmitting(false);
    }
  }

  return (
    <main className="login-page">
      <form className="login-card" onSubmit={handleSubmit}>
        <p className="eyebrow">Visit Hafr Admin</p>
        <h1>Sign in</h1>
        <label>
          Email
          <input
            type="email"
            autoComplete="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            required
          />
        </label>
        <label>
          Password
          <input
            type="password"
            autoComplete="current-password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            required
            minLength={6}
          />
        </label>
        {error ? <p className="error-text">{error}</p> : null}
        <button type="submit" disabled={isSubmitting}>
          {isSubmitting ? "Signing in…" : "Sign in"}
        </button>
      </form>
    </main>
  );
}

function friendlyAuthError(error: unknown): string {
  if (error instanceof FirebaseError) {
    if (error.code === "auth/invalid-credential") {
      return "Invalid email or password.";
    }
    if (error.code === "auth/too-many-requests") {
      return "Too many attempts. Try again later.";
    }
  }

  return "Unable to sign in. Check your details and try again.";
}
