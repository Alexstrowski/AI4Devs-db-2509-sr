/*
  Warnings:

  - You are about to drop the column `company_description` on the `Position` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "Company" ADD COLUMN     "description" TEXT;

-- AlterTable
ALTER TABLE "Position" DROP COLUMN "company_description";
