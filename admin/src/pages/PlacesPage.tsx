// Admin page: place catalog management and bulk actions.
import {useEffect, useMemo, useState} from "react";
import {Link} from "react-router-dom";

import {
  deleteManyPlaces,
  getAllPlaces,
  updateManyPlaceCategories,
} from "../firebase/places";
import {
  Place,
  PlaceCategory,
  categoryDescriptions,
  categoryLabels,
  placeCategories,
} from "../types/place";

let placesCache: Place[] = [];

export function PlacesPage() {
  const [places, setPlaces] = useState<Place[]>(placesCache);
  const [status, setStatus] = useState("");
  const [selectedCategory, setSelectedCategory] =
    useState<PlaceCategory>("restaurant");
  const [targetCategory, setTargetCategory] = useState<PlaceCategory>("cafe");
  const [selectedPlaceIds, setSelectedPlaceIds] = useState<string[]>([]);
  const [isApplying, setIsApplying] = useState(false);

  const visiblePlaces = useMemo(
    () => places.filter((place) => place.category === selectedCategory),
    [places, selectedCategory],
  );

  const allVisibleSelected =
    visiblePlaces.length > 0 && selectedPlaceIds.length === visiblePlaces.length;

  async function loadPlaces() {
    const next = await getAllPlaces();
    placesCache = next;
    setPlaces(next);
  }

  useEffect(() => {
    loadPlaces().catch(() => setStatus("Unable to load places."));
  }, []);

  function handleCategoryChange(category: PlaceCategory) {
    setSelectedCategory(category);
    setSelectedPlaceIds([]);
    if (category === targetCategory) {
      const fallbackCategory =
        placeCategories.find((item) => item !== category) ?? category;
      setTargetCategory(fallbackCategory);
    }
  }

  function togglePlaceSelection(placeId: string) {
    setSelectedPlaceIds((current) =>
      current.includes(placeId)
        ? current.filter((id) => id !== placeId)
        : [...current, placeId],
    );
  }

  function toggleSelectAllVisible() {
    setSelectedPlaceIds((current) =>
      current.length === visiblePlaces.length ? [] : visiblePlaces.map((place) => place.id),
    );
  }

  async function handleBulkCategoryChange() {
    if (selectedPlaceIds.length === 0 || targetCategory === selectedCategory) return;

    setIsApplying(true);
    setStatus("");
    try {
      await updateManyPlaceCategories(selectedPlaceIds, targetCategory);
      await loadPlaces();
      setSelectedPlaceIds([]);
      setSelectedCategory(targetCategory);
      const nextTargetCategory =
        placeCategories.find((category) => category !== targetCategory) ?? targetCategory;
      setTargetCategory(nextTargetCategory);
      setStatus(
        `Moved ${selectedPlaceIds.length} place(s) to ${categoryLabels[targetCategory]}.`,
      );
    } catch {
      setStatus("Unable to change category for the selected places.");
    } finally {
      setIsApplying(false);
    }
  }

  async function handleBulkDelete() {
    if (selectedPlaceIds.length === 0) return;

    const confirmed = window.confirm(
      `Delete ${selectedPlaceIds.length} selected place(s)? This cannot be undone.`,
    );
    if (!confirmed) return;

    setIsApplying(true);
    setStatus("");
    try {
      await deleteManyPlaces(selectedPlaceIds);
      await loadPlaces();
      setSelectedPlaceIds([]);
      setStatus(`Deleted ${selectedPlaceIds.length} place(s).`);
    } catch {
      setStatus("Unable to delete the selected places.");
    } finally {
      setIsApplying(false);
    }
  }

  return (
    <section>
      <div className="page-header">
        <div>
          <p className="eyebrow">Catalog</p>
          <h2>Places</h2>
          <p className="muted">
            Browse records by category, then edit one place or manage many at once.
          </p>
        </div>
        <div className="actions-row">
          <Link className="button-link accent" to="/admin/places/google-import">
            Import from Google
          </Link>
          <Link className="button-link" to="/admin/places/new">
            New place
          </Link>
        </div>
      </div>

      {status ? <p className={status.startsWith("Unable") ? "error-text" : "status-text"}>{status}</p> : null}

      <div className="category-picker" aria-label="Place categories">
        {placeCategories.map((category) => (
          <button
            className={selectedCategory === category ? "is-active" : ""}
            key={category}
            onClick={() => handleCategoryChange(category)}
            type="button"
          >
            <span>{categoryLabels[category]}</span>
            <strong>{places.filter((place) => place.category === category).length}</strong>
          </button>
        ))}
      </div>

      <div className="panel bulk-actions-panel">
        <div className="bulk-actions-summary">
          <strong>{selectedPlaceIds.length}</strong>
          <span>
            selected in {categoryLabels[selectedCategory]}
          </span>
        </div>
        <div className="bulk-actions-controls">
          <label>
            Change selected to
            <select
              disabled={isApplying}
              onChange={(event) =>
                setTargetCategory(event.target.value as PlaceCategory)
              }
              value={targetCategory}
            >
              {placeCategories.map((category) => (
                <option
                  disabled={category === selectedCategory}
                  key={category}
                  value={category}
                >
                  {categoryLabels[category]}
                </option>
              ))}
            </select>
          </label>
          <button
            className="secondary-link"
            disabled={selectedPlaceIds.length === 0 || isApplying}
            onClick={() => setSelectedPlaceIds([])}
            type="button"
          >
            Clear selection
          </button>
          <button
            disabled={
              selectedPlaceIds.length === 0 ||
              isApplying ||
              targetCategory === selectedCategory
            }
            onClick={handleBulkCategoryChange}
            type="button"
          >
            {isApplying ? "Applying..." : "Change category"}
          </button>
          <button
            className="danger-button"
            disabled={selectedPlaceIds.length === 0 || isApplying}
            onClick={handleBulkDelete}
            type="button"
          >
            {isApplying ? "Applying..." : "Delete selected"}
          </button>
        </div>
      </div>

      <CategoryPlacesTable
        allSelected={allVisibleSelected}
        category={selectedCategory}
        isApplying={isApplying}
        onTogglePlace={togglePlaceSelection}
        onToggleSelectAll={toggleSelectAllVisible}
        places={visiblePlaces}
        selectedPlaceIds={selectedPlaceIds}
      />
    </section>
  );
}

function CategoryPlacesTable({
  allSelected,
  category,
  isApplying,
  onTogglePlace,
  onToggleSelectAll,
  places,
  selectedPlaceIds,
}: {
  allSelected: boolean;
  category: PlaceCategory;
  isApplying: boolean;
  onTogglePlace: (placeId: string) => void;
  onToggleSelectAll: () => void;
  places: Place[];
  selectedPlaceIds: string[];
}) {
  return (
    <article className={`category-section category-section-${category}`}>
      <div className="category-section-header">
        <div>
          <p className="eyebrow">{categoryLabels[category]}</p>
          <h3>{places.length} listings</h3>
          <p className="muted">{categoryDescriptions[category]}</p>
        </div>
        <div className="category-section-meta">
          <span>{selectedPlaceIds.length} selected</span>
          <Link className="button-link secondary-link" to="/admin/places/new">
            Add place
          </Link>
        </div>
      </div>

      {places.length === 0 ? (
        <p className="muted">No places in this category yet.</p>
      ) : (
        <div className="table-card">
          <table>
            <thead>
              <tr>
                <th className="checkbox-column">
                  <input
                    aria-label={`Select all ${categoryLabels[category]}`}
                    checked={allSelected}
                    onChange={onToggleSelectAll}
                    type="checkbox"
                  />
                </th>
                <th>Place</th>
                <th>Edit</th>
              </tr>
            </thead>
            <tbody>
              {places.map((place) => (
                <tr key={place.id}>
                  <td className="checkbox-column">
                    <input
                      aria-label={`Select ${place.nameAr || place.name}`}
                      checked={selectedPlaceIds.includes(place.id)}
                      disabled={isApplying}
                      onChange={() => onTogglePlace(place.id)}
                      type="checkbox"
                    />
                  </td>
                  <td>
                    <div className="place-cell">
                      <span>
                        <strong>{place.nameAr || place.name}</strong>
                        <small>{place.address || "No address"}</small>
                      </span>
                    </div>
                  </td>
                  <td>
                    <Link className="button-link table-edit-link" to={`/admin/places/${place.id}`}>
                      Edit
                    </Link>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </article>
  );
}
