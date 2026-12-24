// Admin dashboard security: protected admin-only route.
import {ReactNode, useEffect, useState} from "react";
import {Navigate} from "react-router-dom";
import {User} from "@firebase/auth";

import {isCurrentUserAdmin, listenToAuthState} from "../firebase/auth";
import {publicAppUrl} from "../firebase/config";

type AuthState = {
  loading: boolean;
  user: User | null;
  isAdmin: boolean;
};

export function ProtectedAdminRoute({children}: {children: ReactNode}) {
  const [state, setState] = useState<AuthState>({
    loading: true,
    user: null,
    isAdmin: false,
  });

  useEffect(() => {
    return listenToAuthState(async (user) => {
      if (!user) {
        setState({loading: false, user: null, isAdmin: false});
        return;
      }

      const isAdmin = await isCurrentUserAdmin(user);
      setState({loading: false, user, isAdmin});
    });
  }, []);

  useEffect(() => {
    if (!state.loading && state.user && !state.isAdmin) {
      window.location.assign(publicAppUrl);
    }
  }, [state]);

  if (state.loading) {
    return <div className="screen-center">Checking admin access...</div>;
  }

  if (!state.user) {
    return <Navigate to="/admin/login" replace />;
  }

  if (!state.isAdmin) {
    return <div className="screen-center">Redirecting...</div>;
  }

  return <>{children}</>;
}
