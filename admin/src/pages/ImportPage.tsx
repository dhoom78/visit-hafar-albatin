// Admin page: Google Places preview and reviewed import.
import {FormEvent, useMemo, useState} from "react";
import {
  callPreviewGooglePlacesByCategory,
  callSaveReviewedGooglePlaces,
} from "../firebase/places";
import {
  GooglePlaceCandidate,
  PlaceCategory,
  categoryLabels,
  placeCategories,
} from "../types/place";

const defaultQueries: Record<PlaceCategory, string> = {
  restaurant: "restaurants in Hafr Al Batin, Saudi Arabia",
  cafe: "cafes in Hafr Al Batin, Saudi Arabia",
  entertainment: "entertainment places in Hafr Al Batin, Saudi Arabia",
  heritage: "heritage places in Hafr Al Batin, Saudi Arabia",
  hotels: "hotels in Hafr Al Batin, Saudi Arabia",
};

type CandidateItem = GooglePlaceCandidate & {
  reviewId: string;
};

type ReviewCounts = {
  downloadedCount: number;
  newCount: number;
  existingCount: number;
};

const EMPTY_COUNTS: ReviewCounts = {
  downloadedCount: 0,
  newCount: 0,
  existingCount: 0,
};

export function ImportPage() {
  const [selectedCategories, setSelectedCategories] = useState<PlaceCategory[]>([
    "restaurant",
  ]);
  const [candidates, setCandidates] = useState<CandidateItem[]>([]);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [status, setStatus] = useState("");
  const [isDownloading, setIsDownloading] = useState(false);
  const [isSaving, setIsSaving] = useState(false);
  const [progressLabel, setProgressLabel] = useState("");
  const [reviewCounts, setReviewCounts] = useState<ReviewCounts>(EMPTY_COUNTS);

  const selectedCandidates = useMemo(
    () =>
      candidates.filter(
        (place) => !place.exists && selectedIds.includes(place.reviewId),
      ),
    [candidates, selectedIds],
  );
  const newCandidates = useMemo(
    () => candidates.filter((place) => !place.exists),
    [candidates],
  );

  async function handleImport(event: FormEvent) {
    event.preventDefault();
    await downloadSelectedCategories(selectedCategories);
  }

  async function downloadSelectedCategories(categories: PlaceCategory[]) {
    if (categories.length === 0) {
      setStatus("Select at least one category.");
      return;
    }

    setIsDownloading(true);
    setStatus("");
    setCandidates([]);
    setSelectedIds([]);
    setReviewCounts(EMPTY_COUNTS);
    setProgressLabel(`Downloading ${categoryLabels[categories[0]]}...`);

    try {
      const nextCandidates: CandidateItem[] = [];
      const totals: ReviewCounts = {...EMPTY_COUNTS};

      for (const category of categories) {
        setProgressLabel(`Downloading ${categoryLabels[category]}...`);
        const result = await callPreviewGooglePlacesByCategory(
          category,
          defaultQueries[category],
        );
        const categoryCandidates = result.candidates.map((place) => ({
          ...place,
          reviewId: `${category}:${place.googlePlaceId}`,
        }));

        nextCandidates.push(...categoryCandidates);
        totals.downloadedCount += categoryCandidates.length;
        totals.existingCount += result.existingCount;
        totals.newCount += categoryCandidates.length - result.existingCount;
        setReviewCounts({...totals});
      }

      setCandidates(nextCandidates);
      setSelectedIds(
        nextCandidates
          .filter((place) => !place.exists)
          .map((place) => place.reviewId),
      );
      setProgressLabel("Download completed.");
      setStatus(
        `Downloaded ${nextCandidates.length} place(s). Choose the places you want to add below.`,
      );
    } catch (error) {
      console.error(error);
      setProgressLabel("Download failed.");
      setStatus("Unable to download Google places. Check Cloud Functions logs.");
    } finally {
      setIsDownloading(false);
    }
  }

  function toggleCategory(nextCategory: PlaceCategory) {
    setSelectedCategories((current) =>
      current.includes(nextCategory)
        ? current.filter((item) => item !== nextCategory)
        : [...current, nextCategory],
    );
  }

  function toggleCandidate(reviewId: string) {
    setSelectedIds((current) =>
      current.includes(reviewId)
        ? current.filter((id) => id !== reviewId)
        : [...current, reviewId],
    );
  }

  function selectAllNewCandidates() {
    setSelectedIds(
      candidates.filter((place) => !place.exists).map((place) => place.reviewId),
    );
  }

  function clearSelection() {
    setSelectedIds([]);
  }

  async function handleDownloadAll() {
    await downloadSelectedCategories([...placeCategories]);
  }

  async function saveSelectedCandidates() {
    if (selectedCandidates.length === 0) {
      setStatus("Select at least one new place to add.");
      return;
    }

    setIsSaving(true);
    setStatus("");

    try {
      const result = await callSaveReviewedGooglePlaces(
        selectedCandidates.map(stripReviewId),
      );
      const savedIds = new Set(result.savedIds);
      setCandidates((current) =>
        current.map((place) =>
          savedIds.has(place.googlePlaceId) ? {...place, exists: true} : place,
        ),
      );
      setSelectedIds([]);
      setReviewCounts((current) => ({
        ...current,
        newCount: Math.max(0, current.newCount - result.createdCount),
        existingCount: current.existingCount + result.createdCount,
      }));
      setStatus(
        `Added ${result.createdCount} place(s). Existing places were not edited.`,
      );
    } catch (error) {
      console.error(error);
      setStatus("Unable to add selected places.");
    } finally {
      setIsSaving(false);
    }
  }

  const isBusy = isDownloading || isSaving;
  const hasActivity =
    isBusy || progressLabel || reviewCounts.downloadedCount > 0;

  return (
    <section>
      <div className="page-header">
        <div>
          <p className="eyebrow">Google Places</p>
          <h2>Import from Google</h2>
        </div>
        <button
          className="accent"
          disabled={isBusy}
          type="button"
          onClick={handleDownloadAll}
        >
          {isDownloading ? "Downloading places..." : "Sync All"}
        </button>
      </div>

      {status && status.startsWith("Unable") ? (
        <p className="error-text">{status}</p>
      ) : null}

      {hasActivity ? (
        <div className="panel import-progress-panel">
          <div>
            <h3>{isDownloading ? "Downloading..." : "Last download"}</h3>
            <p className="muted">{progressLabel}</p>
          </div>
          <div className="import-progress-stats">
            <div>
              <span>Downloaded</span>
              <strong>{reviewCounts.downloadedCount}</strong>
            </div>
            <div>
              <span>New</span>
              <strong>{reviewCounts.newCount}</strong>
            </div>
            <div>
              <span>Already saved</span>
              <strong>{reviewCounts.existingCount}</strong>
            </div>
            <div>
              <span>Selected</span>
              <strong>{selectedCandidates.length}</strong>
            </div>
          </div>
        </div>
      ) : null}

      <form className="panel form-grid" onSubmit={handleImport}>
        <div className="panel-heading full-span">
          <div>
            <h3>Import by category</h3>
          </div>
        </div>
        <div className="category-checkbox-grid full-span">
          {placeCategories.map((item) => (
            <label className="category-checkbox-card" key={item}>
              <input
                checked={selectedCategories.includes(item)}
                disabled={isBusy}
                onChange={() => toggleCategory(item)}
                type="checkbox"
              />
              <span>{categoryLabels[item]}</span>
            </label>
          ))}
        </div>
        <div className="actions-row full-span">
          <button disabled={isBusy} type="submit">
            {isDownloading ? "Downloading..." : "Download and review"}
          </button>
        </div>
      </form>

      {status && !status.startsWith("Unable") ? (
        <p className="status-text">{status}</p>
      ) : null}

      {newCandidates.length > 0 ? (
        <div className="panel import-review-toolbar">
          <div>
            <h3>{isDownloading ? "Downloading places..." : "Downloaded places"}</h3>
          </div>
          <div className="actions-row">
            <button
              className="secondary-link"
              disabled={isBusy || reviewCounts.newCount === 0}
              onClick={selectAllNewCandidates}
              type="button"
            >
              Select all
            </button>
            <button
              className="secondary-link"
              disabled={isBusy || selectedIds.length === 0}
              onClick={clearSelection}
              type="button"
            >
              Clear
            </button>
            <button
              disabled={isBusy || selectedCandidates.length === 0}
              onClick={saveSelectedCandidates}
              type="button"
            >
              {isSaving ? "Adding..." : "Add selected places"}
            </button>
          </div>
        </div>
      ) : null}

      {newCandidates.length > 0 ? (
        <div className="import-review-grid">
          {newCandidates.map((place) => (
            <GooglePlaceReviewCard
              isBusy={isBusy}
              isSelected={selectedIds.includes(place.reviewId)}
              key={place.reviewId}
              onToggle={() => toggleCandidate(place.reviewId)}
              place={place}
            />
          ))}
        </div>
      ) : null}
    </section>
  );
}

function stripReviewId(place: CandidateItem): GooglePlaceCandidate {
  const {reviewId, ...candidate} = place;
  void reviewId;
  return candidate;
}

function GooglePlaceReviewCard({
  isBusy,
  isSelected,
  onToggle,
  place,
}: {
  isBusy: boolean;
  isSelected: boolean;
  onToggle: () => void;
  place: CandidateItem;
}) {
  return (
    <article className={`google-place-card ${isSelected ? "is-selected" : ""}`}>
      <label className="google-place-select">
        <input
          checked={isSelected}
          disabled={isBusy || place.exists}
          onChange={onToggle}
          type="checkbox"
        />
        <span>
          {place.exists ? "Already saved" : isSelected ? "Selected" : "Not selected"}
        </span>
      </label>
      <div className="google-place-photo">
        {place.photoUrl ? (
          <img alt={place.nameAr || place.name} src={place.photoUrl} />
        ) : (
          <span>No photo</span>
        )}
      </div>
      <div className="google-place-card-body">
        <div>
          <span
            className={
              place.exists
                ? "status-pill status-duplicate"
                : "status-pill status-ready"
            }
          >
            {place.exists ? "Will not edit" : "Ready to add"}
          </span>
          <p className="eyebrow">{categoryLabels[place.category]}</p>
          <h3>{place.nameAr || place.name}</h3>
          <p className="muted">{place.address || "No address"}</p>
        </div>
        <div className="google-place-meta">
          <span>
            {place.rating ? `${place.rating.toFixed(1)} rating` : "No rating"}
          </span>
          <span>{place.userRatingsTotal} reviews</span>
          {place.phone ? <span>{place.phone}</span> : null}
        </div>
      </div>
    </article>
  );
}
