library(dplyr)

features <- read.table("UCI HAR Dataset/features.txt", col.names = c("n", "functions"))
activities <- read.table("UCI HAR Dataset/activity_labels.txt", col.names = c("Code", "Activity"))

subject_train <- read.table("UCI HAR Dataset/train/subject_train.txt", col.names = "Subject")
x_train <- read.table("UCI HAR Dataset/train/X_train.txt", col.names = features$functions)
y_train <- read.table("UCI HAR Dataset/train/y_train.txt", col.names = "Code")

subject_test <- read.table("UCI HAR Dataset/test/subject_test.txt", col.names = "Subject")
x_test <- read.table("UCI HAR Dataset/test/X_test.txt", col.names = features$functions)
y_test <- read.table("UCI HAR Dataset/test/y_test.txt", col.names = "Code")

x <- rbind(x_train, x_test)
y <- rbind(y_train, y_test)
subject <- rbind(subject_train, subject_test)
merged_data <- cbind(subject, y, x)

mean_sd <- merged_data %>%
        select(Subject, Code, contains("mean"), contains("std"))

mean_sd <- merge(mean_sd, activities, by = "Code") %>%
        relocate(Activity, .after = Code)

names(mean_sd) <- gsub("^t", "Time", names(mean_sd))
names(mean_sd) <- gsub("^f", "Frequency", names(mean_sd))
names(mean_sd) <- gsub("Acc", "Accelerometer", names(mean_sd))
names(mean_sd) <- gsub("Gyro", "Gyroscope", names(mean_sd))
names(mean_sd) <- gsub("Mag", "Magnitude", names(mean_sd))
names(mean_sd) <- gsub("BodyBody", "Body", names(mean_sd))

final_data <- mean_sd %>%
        group_by(Subject, Activity) %>%
        summarise_all(mean)

write.table(final_data, "FinalData.txt", row.name = FALSE)



