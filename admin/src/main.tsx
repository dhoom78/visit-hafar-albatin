// Admin dashboard: React entry point and protected route setup.
import React from "react";
import ReactDOM from "react-dom/client";
import {Navigate, RouterProvider, createBrowserRouter} from "react-router-dom";

import {AdminLayout} from "./components/AdminLayout";
import {ProtectedAdminRoute} from "./components/ProtectedAdminRoute";
import {ImportPage} from "./pages/ImportPage";
import {LoginPage} from "./pages/LoginPage";
import {PlaceFormPage} from "./pages/PlaceFormPage";
import {PlacesPage} from "./pages/PlacesPage";
import "./styles/global.css";

const router = createBrowserRouter([
  {
    path: "/",
    element: <Navigate to="/admin/places" replace />,
  },
  {
    path: "/admin/login",
    element: <LoginPage />,
  },
  {
    path: "/admin",
    element: (
      <ProtectedAdminRoute>
        <AdminLayout />
      </ProtectedAdminRoute>
    ),
    children: [
      {
        index: true,
        element: <Navigate to="/admin/places" replace />,
      },
      {
        path: "dashboard",
        element: <Navigate to="/admin/places" replace />,
      },
      {
        path: "places",
        element: <PlacesPage />,
      },
      {
        path: "places/new",
        element: <PlaceFormPage mode="create" />,
      },
      {
        path: "places/google-import",
        element: <ImportPage />,
      },
      {
        path: "places/:id",
        element: <PlaceFormPage mode="edit" />,
      },
    ],
  },
]);

ReactDOM.createRoot(document.getElementById("root")!).render(
  <React.StrictMode>
    <RouterProvider router={router} />
  </React.StrictMode>,
);
