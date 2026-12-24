// Admin page: create and edit place form.
import {FormEvent, useEffect, useState} from "react";
import {useNavigate, useParams} from "react-router-dom";
import {getDownloadURL, ref, uploadBytes} from "@firebase/storage";

import {
  DuplicatePlaceError,
  createPlace,
  deletePlace,
  getPlaceById,
  updatePlace,
} from "../firebase/places";
import {
  PlaceCategory,
  PlaceFormValues,
  categoryLabels,
  placeCategories,
} from "../types/place";
import {storage} from "../firebase/config";

const defaultValues: PlaceFormValues = {
  name: "",
  nameAr: "",
  category: "restaurant",
  city: "Hafr Al Batin",
  address: "",
  lat: 0,
  lng: 0,
  googlePlaceId: "",
  googleMapsUrl: "",
  rating: 0,
  userRatingsTotal: 0,
  phone: "",
  website: "",
  photoUrl: "",
  types: [],
  source: "manual",
  isActive: true,
  isFeatured: false,
  isVerified: true,
  manualEdited: true,
};

export function PlaceFormPage({mode}: {mode: "create" | "edit"}) {
  const navigate = useNavigate();
  const {id} = useParams();
  const [values, setValues] = useState<PlaceFormValues>(defaultValues);
  const [status, setStatus] = useState("");
  const [isSaving, setIsSaving] = useState(false);
  const [isDeleting, setIsDeleting] = useState(false);
  const [imageFile, setImageFile] = useState<File | null>(null);

  useEffect(() => {
    if (mode !== "edit" || !id) return;

    getPlaceById(id)
      .then((place) => {
        if (!place) {
          setStatus("Place not found.");
          return;
        }
        setValues({
          name: place.name,
          nameAr: place.nameAr,
          category: place.category,
          city: place.city,
          address: place.address,
          lat: place.lat,
          lng: place.lng,
          googlePlaceId: place.googlePlaceId,
          googleMapsUrl: place.googleMapsUrl,
          rating: place.rating,
          userRatingsTotal: place.userRatingsTotal,
          phone: place.phone,
          website: place.website,
          photoUrl: place.photoUrl,
          types: place.types,
          source: place.source,
          isActive: place.isActive,
          isFeatured: place.isFeatured,
          isVerified: place.isVerified,
          manualEdited: true,
        });
      })
      .catch(() => setStatus("Unable to load place."));
  }, [id, mode]);

  async function handleSubmit(event: FormEvent) {
    event.preventDefault();
    setIsSaving(true);
    setStatus("");

    let photoUrl = values.photoUrl.trim();

    try {
      if (imageFile) {
        photoUrl = await uploadPlaceImage(imageFile, id ?? "new");
      }
    } catch (error) {
      console.error(error);
      setStatus("Unable to upload picture.");
      setIsSaving(false);
      return;
    }

    const payload = {
      ...values,
      photoUrl,
      lat: Number(values.lat),
      lng: Number(values.lng),
      rating: Number(values.rating),
      userRatingsTotal: Number(values.userRatingsTotal),
      googleMapsUrl:
        values.googleMapsUrl ||
        (values.lat && values.lng
          ? `https://www.google.com/maps/search/?api=1&query=${values.lat},${values.lng}`
          : ""),
    };

    try {
      if (mode === "create") {
        await createPlace(payload);
      } else if (id) {
        await updatePlace(id, payload);
      }
      navigate("/admin/places");
    } catch (error) {
      if (error instanceof DuplicatePlaceError) {
        setStatus(
          `This place already exists: ${
            error.existingPlace.nameAr || error.existingPlace.name
          }. It was not added again.`,
        );
      } else {
        console.error(error);
        setStatus("Unable to save place.");
      }
    } finally {
      setIsSaving(false);
    }
  }

  async function handleDelete() {
    if (!id || mode !== "edit") return;

    const confirmed = window.confirm(
      "Delete this place? This will remove it from Firestore.",
    );
    if (!confirmed) return;

    setIsDeleting(true);
    setStatus("");

    try {
      await deletePlace(id);
      navigate("/admin/places");
    } catch (error) {
      console.error(error);
      setStatus("Unable to delete place.");
    } finally {
      setIsDeleting(false);
    }
  }

  function updateValue<K extends keyof PlaceFormValues>(
    key: K,
    value: PlaceFormValues[K],
  ) {
    setValues((current) => ({...current, [key]: value}));
  }

  async function handleImageChange(file: File | undefined) {
    setImageFile(file ?? null);
    if (file) {
      updateValue("photoUrl", URL.createObjectURL(file));
    }
  }

  async function uploadPlaceImage(file: File, placeId: string): Promise<string> {
    const extension = file.name.split(".").pop()?.toLowerCase() || "jpg";
    const baseName = file.name.replace(/\.[^/.]+$/, "");
    const safeName = `${Date.now()}-${baseName.replace(/[^a-z0-9]+/gi, "-")}`;
    const imageRef = ref(
      storage,
      `place-images/${placeId}/${safeName}.${extension}`,
    );
    const snapshot = await uploadBytes(imageRef, file, {contentType: file.type});
    return getDownloadURL(snapshot.ref);
  }

  return (
    <section>
      <div className="page-header">
        <div>
          <p className="eyebrow">
            {mode === "create" ? "New place" : "Edit place"}
          </p>
          <h2>{mode === "create" ? "Add place" : "Edit place"}</h2>
          <p className="muted">
            Add the place details, attach a picture, or update the catalog record.
          </p>
        </div>
      </div>

      <form className="form-grid panel" onSubmit={handleSubmit}>
        <label>
          Name
          <input
            value={values.name}
            onChange={(event) => updateValue("name", event.target.value)}
            required
          />
        </label>
        <label>
          Arabic name
          <input
            value={values.nameAr}
            onChange={(event) => updateValue("nameAr", event.target.value)}
            required
          />
        </label>
        <label>
          Category
          <select
            value={values.category}
            onChange={(event) =>
              updateValue("category", event.target.value as PlaceCategory)
            }
          >
            {placeCategories.map((category) => (
              <option key={category} value={category}>
                {categoryLabels[category]}
              </option>
            ))}
          </select>
        </label>
        <label>
          Address
          <input
            value={values.address}
            onChange={(event) => updateValue("address", event.target.value)}
          />
        </label>
        <label>
          Phone
          <input
            value={values.phone}
            onChange={(event) => updateValue("phone", event.target.value)}
          />
        </label>
        <label>
          Google Maps URL
          <input
            value={values.googleMapsUrl}
            onChange={(event) => updateValue("googleMapsUrl", event.target.value)}
          />
        </label>
        <div className="image-field full-span">
          <div className="image-preview">
            {values.photoUrl ? (
              <img alt={values.name || "Place picture preview"} src={values.photoUrl} />
            ) : (
              <span>No picture</span>
            )}
          </div>
          <div className="image-controls">
            <label>
              Picture upload
              <input
                accept="image/*"
                onChange={(event) => handleImageChange(event.target.files?.[0])}
                type="file"
              />
            </label>
            <label>
              Or picture URL
              <input
                placeholder="https://..."
                value={imageFile ? "" : values.photoUrl}
                onChange={(event) => {
                  setImageFile(null);
                  updateValue("photoUrl", event.target.value);
                }}
              />
            </label>
          </div>
        </div>
        <label>
          Rating
          <input
            type="number"
            step="0.1"
            value={values.rating}
            onChange={(event) => updateValue("rating", Number(event.target.value))}
          />
        </label>
        <label>
          User ratings total
          <input
            type="number"
            value={values.userRatingsTotal}
            onChange={(event) =>
              updateValue("userRatingsTotal", Number(event.target.value))
            }
          />
        </label>
        {status ? <p className="error-text full-span">{status}</p> : null}
        <div className="actions-row form-actions full-span">
          <button type="submit" disabled={isSaving}>
            {isSaving ? "Saving..." : "Save place"}
          </button>
          {mode === "edit" ? (
            <button
              className="danger-button"
              disabled={isDeleting || isSaving}
              onClick={handleDelete}
              type="button"
            >
              {isDeleting ? "Deleting..." : "Delete place"}
            </button>
          ) : null}
        </div>
      </form>
    </section>
  );
}
