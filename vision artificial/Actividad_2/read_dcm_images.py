import matplotlib.pyplot as plt
import pydicom

# Load the DICOM file
ds = pydicom.dcmread("ID_0003_AGE_0075_CONTRAST_1_CT.dcm")

# 1. Print all metadata tags
print(ds)

# 2. Access specific metadata fields
print("Patient ID:", ds.PatientID)
print("Modality:", ds.Modality)

# 3. Extract and display the image array
pixel_array = ds.pixel_array
plt.imshow(pixel_array, cmap=plt.cm.bone)
plt.axis("off")
plt.show()