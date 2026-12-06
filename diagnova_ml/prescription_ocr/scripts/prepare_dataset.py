
import csv
from pathlib import Path
from PIL import Image

# =====================================================
# DIAGNOVA AI - PRESCRIPTION OCR DATA PREPARATION
# =====================================================

PROJECT_DIR = Path(__file__).resolve().parent.parent
DATASET_DIR = PROJECT_DIR / "dataset"
SOURCE_IMAGES_DIR = DATASET_DIR / "images"

PROCESSED_DIR = DATASET_DIR / "processed"

IMAGE_HEIGHT = 64
IMAGE_WIDTH = 512

SPLITS = ["train", "validation", "test"]


def preprocess_image(source_path, destination_path):
    """Convert image to grayscale, resize and pad to fixed size."""

    with Image.open(source_path) as image:
        image = image.convert("L")

        original_width, original_height = image.size

        if original_width <= 0 or original_height <= 0:
            raise ValueError("Invalid image dimensions")

        # Preserve aspect ratio.
        scale = min(
            IMAGE_WIDTH / original_width,
            IMAGE_HEIGHT / original_height
        )

        new_width = max(1, int(original_width * scale))
        new_height = max(1, int(original_height * scale))

        image = image.resize(
            (new_width, new_height),
            Image.Resampling.LANCZOS
        )

        # White background.
        canvas = Image.new(
            "L",
            (IMAGE_WIDTH, IMAGE_HEIGHT),
            color=255
        )

        # Center vertically and align text to the left.
        x_offset = 0
        y_offset = (IMAGE_HEIGHT - new_height) // 2

        canvas.paste(image, (x_offset, y_offset))

        destination_path.parent.mkdir(
            parents=True,
            exist_ok=True
        )

        canvas.save(destination_path, format="PNG")


def process_split(split_name):
    csv_path = DATASET_DIR / f"{split_name}.csv"

    if not csv_path.exists():
        print(f"[ERROR] Missing CSV: {csv_path}")
        return False

    output_folder = PROCESSED_DIR / split_name
    output_csv = PROCESSED_DIR / f"{split_name}.csv"

    output_folder.mkdir(parents=True, exist_ok=True)

    successful = 0
    missing = 0
    failed = 0

    with open(csv_path, "r", encoding="utf-8-sig", newline="") as file:
        reader = csv.DictReader(file)

        if not reader.fieldnames or not {"image", "text"}.issubset(
            set(reader.fieldnames)
        ):
            print(
                f"[ERROR] {split_name}.csv must contain "
                "'image' and 'text' columns."
            )
            return False

        with open(
            output_csv, "w", encoding="utf-8", newline=""
        ) as output_file:

            writer = csv.DictWriter(
                output_file,
                fieldnames=["image", "text"]
            )
            writer.writeheader()

            for row in reader:
                image_name = (row.get("image") or "").strip()
                text = (row.get("text") or "").strip()

                if not image_name or not text:
                    failed += 1
                    continue

                source_path = SOURCE_IMAGES_DIR / image_name

                if not source_path.exists():
                    print(f"[MISSING] {image_name}")
                    missing += 1
                    continue

                destination_path = output_folder / image_name

                try:
                    preprocess_image(
                        source_path,
                        destination_path
                    )

                    relative_path = destination_path.relative_to(
                        DATASET_DIR
                    )

                    writer.writerow({
                        "image": relative_path.as_posix(),
                        "text": text
                    })

                    successful += 1

                except Exception as error:
                    print(f"[FAILED] {image_name}: {error}")
                    failed += 1

    print(f"\n--- {split_name.upper()} RESULTS ---")
    print(f"Processed images : {successful}")
    print(f"Missing images   : {missing}")
    print(f"Failed rows      : {failed}")
    print(f"Output CSV       : {output_csv}")

    return successful > 0


def main():
    print("======================================")
    print(" DIAGNOVA PRESCRIPTION OCR PREPARATION")
    print("======================================")

    if not SOURCE_IMAGES_DIR.exists():
        print(f"[ERROR] Images folder not found: {SOURCE_IMAGES_DIR}")
        return

    results = []

    for split in SPLITS:
        results.append(process_split(split))

    print("\n======================================")
    if all(results):
        print("DATASET PREPARATION COMPLETED!")
    else:
        print("DATASET PREPARATION FINISHED WITH ERRORS.")
    print("======================================")


if __name__ == "__main__":
    main()
